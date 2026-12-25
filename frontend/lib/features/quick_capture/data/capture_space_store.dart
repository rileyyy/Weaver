/// Remembers, per user on this device, which Space quick capture last saved
/// to, so the next capture defaults to it.
abstract class CaptureSpaceStore {
  Future<String?> read(String userId);

  Future<void> write(String userId, String spaceId);
}
