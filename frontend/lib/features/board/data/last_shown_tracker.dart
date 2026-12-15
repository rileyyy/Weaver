import 'package:injectable/injectable.dart';
import 'package:weaver/features/board/data/last_shown_store.dart';
import 'package:weaver/features/board/models/last_shown.dart';
import 'package:weaver/shared/data/current_user.dart';

/// Remembers what the board shows for whoever is signed in.
@injectable
class LastShownTracker {
  LastShownTracker(this._store, this._currentUser);

  final LastShownStore _store;
  final CurrentUser _currentUser;
  LastShown? _remembered;

  /// What the signed-in user was last shown on this device, if anything.
  Future<LastShown?> recall() async {
    final userId = _currentUser.currentUserId;
    if (userId == null) return null;
    return _remembered = await _store.read(userId);
  }

  /// The board reports what shows on every change, most of which (a
  /// drill-in, a filter) leave the View and tab as they were, so only a
  /// real change is written.
  Future<void> remember(LastShown shown) async {
    final userId = _currentUser.currentUserId;
    if (userId == null || shown == _remembered) return;
    _remembered = shown;
    await _store.write(userId, shown);
  }
}
