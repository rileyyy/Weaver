import 'dart:async';

import 'package:flutter/material.dart';

import 'package:weaver/core/di/injection.dart';
import 'package:weaver/core/theme/app_theme.dart';
import 'package:weaver/core/theme/appearance.dart';
import 'package:weaver/core/theme/appearance_view_model.dart';
import 'package:weaver/features/admin/admin_view.dart';
import 'package:weaver/features/auth/auth_gate.dart';
import 'package:weaver/features/board/board_view.dart';
import 'package:weaver/features/quick_capture/quick_capture_host.dart';
import 'package:weaver/features/work_item_detail/work_item_detail_view.dart';

class WeaverApp extends StatefulWidget {
  const WeaverApp({super.key});

  @override
  State<WeaverApp> createState() => _WeaverAppState();
}

class _WeaverAppState extends State<WeaverApp> {
  final AppearanceViewModel _appearance = getIt<AppearanceViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(_appearance.load());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appearance,
      builder: (context, _) => _app(_appearance.appearance),
    );
  }

  Widget _app(Appearance appearance) {
    return MaterialApp(
      title: 'Weaver',
      theme: AppTheme.light(appearance.scheme),
      darkTheme: AppTheme.dark(appearance.scheme),
      themeMode: appearance.mode,
      // The debug banner's hit-test region sits in the same top-right
      // corner as AppBar actions (see BoardView's sign-out button), so it
      // can swallow taps meant for them in debug builds. It's stripped
      // automatically from profile/release builds either way.
      debugShowCheckedModeBanner: false,
      // The composition root: the only place that knows how features fit
      // together, so they don't import each other.
      home: AuthGate(
        signedInBuilder: (user, onLogout) => QuickCaptureHost(
          openWorkItemDetails: showWorkItemDetailDialog,
          child: BoardView(
            onLogout: onLogout,
            openWorkItemDetails: showWorkItemDetailDialog,
            openAdmin: user.isAdmin ? showAdminPage : null,
          ),
        ),
      ),
    );
  }
}
