import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:weaver/features/quick_capture/data/capture_space_store.dart';

/// Not secret; secure storage is simply the one storage plugin the app
/// already has (see `FlutterSecureLastShownStore`).
@LazySingleton(as: CaptureSpaceStore)
class FlutterSecureCaptureSpaceStore implements CaptureSpaceStore {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static String _key(String userId) => 'quick_capture_space.$userId';

  @override
  Future<String?> read(String userId) async {
    try {
      return await _storage.read(key: _key(userId));
    } on Exception {
      // Unreadable storage only means defaulting to the first Space.
      return null;
    }
  }

  @override
  Future<void> write(String userId, String spaceId) async {
    try {
      await _storage.write(key: _key(userId), value: spaceId);
    } on Exception {
      // Best-effort, like reading.
    }
  }
}
