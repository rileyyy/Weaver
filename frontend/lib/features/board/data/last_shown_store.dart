import 'package:weaver/features/board/models/last_shown.dart';

/// Keeps [LastShown] on this device, per user, so someone else signing in
/// on the same device doesn't open where the last person left off.
abstract class LastShownStore {
  Future<LastShown?> read(String userId);

  Future<void> write(String userId, LastShown shown);
}
