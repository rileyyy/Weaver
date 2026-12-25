import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:weaver/features/quick_capture/data/capture_inbox.dart';
import 'package:weaver/features/quick_capture/models/shared_payload.dart';

/// The Dart end of `MainActivity`'s `weaver/quick_capture` channel. Only
/// Android sends anything; elsewhere there is never a pending capture.
@LazySingleton(as: CaptureInbox)
class PlatformCaptureInbox implements CaptureInbox {
  PlatformCaptureInbox() {
    if (_isAndroid) _channel.setMethodCallHandler(_onCall);
  }

  static const MethodChannel _channel = MethodChannel('weaver/quick_capture');

  // Never closed: the inbox lives as long as the app, like the channel.
  final StreamController<void> _arrivals = StreamController<void>.broadcast();

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Stream<void> get arrivals => _arrivals.stream;

  @override
  Future<SharedPayload?> takePending() async {
    if (!_isAndroid) return null;
    try {
      final map = await _channel.invokeMapMethod<Object?, Object?>(
        'takePending',
      );
      return map == null ? null : SharedPayload.fromChannel(map);
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<void> finishShare(String message) async {
    if (!_isAndroid) return;
    await _channel.invokeMethod<void>('finishShare', {'message': message});
  }

  Future<void> _onCall(MethodCall call) async {
    if (call.method == 'captureArrived') _arrivals.add(null);
  }
}
