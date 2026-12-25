import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/core/di/injection.dart';
import 'package:weaver/features/quick_capture/data/capture_inbox.dart';
import 'package:weaver/features/quick_capture/models/capture_draft.dart';
import 'package:weaver/features/quick_capture/models/capture_origin.dart';
import 'package:weaver/features/quick_capture/models/shared_payload.dart';
import 'package:weaver/features/quick_capture/quick_capture_sheet.dart';
import 'package:weaver/features/quick_capture/quick_capture_view_model.dart';
import 'package:weaver/shared/models/work_item.dart';
import 'package:weaver/shared/navigation/work_item_detail_opener.dart';

/// Opens the quick-capture sheet over [child] whenever something is shared
/// to Weaver or its home-screen widget is tapped.
///
/// It sits inside the signed-in part of the app, so a capture that arrives
/// while signed out waits in the [CaptureInbox] until sign-in mounts this,
/// then opens.
class QuickCaptureHost extends StatefulWidget {
  const QuickCaptureHost({
    super.key,
    required this.child,
    this.openWorkItemDetails,
    this.inbox,
    this.createViewModel,
  });

  final Widget child;
  final WorkItemDetailOpener? openWorkItemDetails;
  final CaptureInbox? inbox;
  final QuickCaptureViewModel Function()? createViewModel;

  @override
  State<QuickCaptureHost> createState() => _QuickCaptureHostState();
}

class _QuickCaptureHostState extends State<QuickCaptureHost> {
  late final CaptureInbox _inbox = widget.inbox ?? getIt<CaptureInbox>();
  StreamSubscription<void>? _arrivals;
  bool _isOpen = false;

  @override
  void initState() {
    super.initState();
    _arrivals = _inbox.arrivals.listen((_) => unawaited(_openPending()));
    // After the first frame, so the sheet opens over the board rather than
    // racing its first build.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => unawaited(_openPending()),
    );
  }

  @override
  void dispose() {
    unawaited(_arrivals?.cancel());
    super.dispose();
  }

  /// One sheet at a time: a capture that arrives while one is open waits in
  /// the inbox and opens when this one closes.
  Future<void> _openPending() async {
    if (_isOpen || !mounted) return;
    final payload = await _inbox.takePending();
    if (payload == null || !mounted) return;

    _isOpen = true;
    try {
      await _capture(payload);
    } finally {
      _isOpen = false;
    }
    await _openPending();
  }

  Future<void> _capture(SharedPayload payload) async {
    final viewModel =
        widget.createViewModel?.call() ?? getIt<QuickCaptureViewModel>();
    final messenger = ScaffoldMessenger.maybeOf(context);
    final WorkItem? item;
    try {
      item = await showQuickCaptureSheet(
        context,
        viewModel: viewModel,
        draft: CaptureDraft.fromPayload(payload),
      );
    } finally {
      viewModel.dispose();
    }
    if (item == null) return;

    final message = 'Added #${item.number} to Weaver';
    if (payload.origin == CaptureOrigin.share) {
      // Back to the app the user shared from, as share targets do.
      await _inbox.finishShare(message);
      return;
    }
    messenger?.showSnackBar(
      SnackBar(content: Text(message), action: _openAction(item)),
    );
  }

  SnackBarAction? _openAction(WorkItem item) {
    final open = widget.openWorkItemDetails;
    if (open == null) return null;
    return SnackBarAction(
      label: 'Open',
      onPressed: () {
        if (mounted) unawaited(open(context, workItemId: item.id));
      },
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
