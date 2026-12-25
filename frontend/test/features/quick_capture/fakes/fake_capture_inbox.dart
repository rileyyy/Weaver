import 'dart:async';

import 'package:weaver/features/quick_capture/data/capture_inbox.dart';
import 'package:weaver/features/quick_capture/models/shared_payload.dart';

class FakeCaptureInbox implements CaptureInbox {
  SharedPayload? pending;
  final List<String> finishedShares = [];
  final StreamController<void> _arrivals = StreamController<void>.broadcast();

  /// As Android does when a share arrives while the app is running.
  void deliver(SharedPayload payload) {
    pending = payload;
    _arrivals.add(null);
  }

  Future<void> close() => _arrivals.close();

  @override
  Stream<void> get arrivals => _arrivals.stream;

  @override
  Future<SharedPayload?> takePending() async {
    final taken = pending;
    pending = null;
    return taken;
  }

  @override
  Future<void> finishShare(String message) async => finishedShares.add(message);
}
