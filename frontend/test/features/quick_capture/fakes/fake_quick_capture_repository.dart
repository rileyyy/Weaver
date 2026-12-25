import 'dart:async';

import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/features/quick_capture/data/quick_capture_repository.dart';
import 'package:weaver/features/quick_capture/models/shared_file.dart';
import 'package:weaver/shared/models/work_item.dart';

import '../../../shared/fakes/work_items.dart';

/// Records every write in [calls]; [failOn] names the step that throws
/// [error] next (then clears, so a retry succeeds).
class FakeQuickCaptureRepository implements QuickCaptureRepository {
  final List<String> calls = [];
  String? failOn;
  ApiException error = const ApiException('Boom');
  Completer<void>? gate;

  Future<void> _step(String call) async {
    calls.add(call);
    await gate?.future;
    if (failOn != null && call.startsWith(failOn!)) {
      failOn = null;
      throw error;
    }
  }

  @override
  Future<WorkItem> createItem({
    required String spaceId,
    required String statusId,
    required String title,
    String? description,
  }) async {
    await _step('create $spaceId $statusId $title ${description ?? '-'}');
    return workItem('new', number: 42, spaceId: spaceId, title: title);
  }

  @override
  Future<WorkItem> setWhen(WorkItem item, String when) async {
    await _step('when ${item.id} v${item.version} $when');
    return withVersion(item, item.version + 1);
  }

  @override
  Future<void> addUrlLink(String workItemId, String url) =>
      _step('link $workItemId $url');

  @override
  Future<void> attachFile(String workItemId, SharedFile file) =>
      _step('file $workItemId ${file.fileName}');
}
