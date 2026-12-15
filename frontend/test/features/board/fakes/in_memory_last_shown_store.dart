import 'package:weaver/features/board/data/last_shown_store.dart';
import 'package:weaver/features/board/models/last_shown.dart';

/// flutter_secure_storage has no test-environment implementation.
class InMemoryLastShownStore implements LastShownStore {
  final Map<String, LastShown> byUser = {};
  int writes = 0;

  @override
  Future<LastShown?> read(String userId) async => byUser[userId];

  @override
  Future<void> write(String userId, LastShown shown) async {
    writes++;
    byUser[userId] = shown;
  }
}
