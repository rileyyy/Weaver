import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:weaver/features/board/data/last_shown_store.dart';
import 'package:weaver/features/board/models/last_shown.dart';
import 'package:weaver/features/board/views/board_tab.dart';

/// Not secret; it lives in secure storage only because that plugin is
/// already how the session survives a restart, and a second storage plugin
/// isn't worth it for two values.
@LazySingleton(as: LastShownStore)
class FlutterSecureLastShownStore implements LastShownStore {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static String _viewKey(String userId) => 'last_shown_view.$userId';

  static String _tabKey(String userId) => 'last_shown_tab.$userId';

  @override
  Future<LastShown?> read(String userId) async {
    try {
      final viewId = await _storage.read(key: _viewKey(userId));
      if (viewId == null) return null;
      final tabName = await _storage.read(key: _tabKey(userId));
      // A tab dropped in a later version reads as unknown.
      return LastShown(
        viewId: viewId,
        tab: BoardTab.values.asNameMap()[tabName],
      );
    } on Exception {
      // Unreadable storage only means opening the default View.
      return null;
    }
  }

  @override
  Future<void> write(String userId, LastShown shown) async {
    try {
      await _storage.write(key: _viewKey(userId), value: shown.viewId);
      await _storage.write(key: _tabKey(userId), value: shown.tab?.name);
    } on Exception {
      // Best-effort: failing to remember only means opening the default
      // View next time.
    }
  }
}
