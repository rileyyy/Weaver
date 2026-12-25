import 'package:weaver/features/quick_capture/models/shared_payload.dart';

/// Where captures from outside the app arrive: Android's share sheet and the
/// home-screen widget.
abstract class CaptureInbox {
  /// The capture waiting to be shown, if any. Taken once: a second call
  /// answers null, so a rebuild doesn't reopen the sheet.
  Future<SharedPayload?> takePending();

  /// Fires when a capture arrives while the app is already running; collect
  /// it with [takePending]. A signal rather than the payload, so a capture
  /// that arrives before anyone listens still waits in [takePending].
  Stream<void> get arrivals;

  /// Hands the user back to the app they shared from, with [message] as a
  /// toast because Weaver's own UI goes away with it.
  Future<void> finishShare(String message);
}
