import 'package:weaver/features/board/views/board_tab.dart';

/// The View and tab the board last showed on this device, so the next
/// launch can open where the user left off.
class LastShown {
  const LastShown({required this.viewId, this.tab});

  final String viewId;

  /// Null when only the View is known, which opens it in its own layout.
  final BoardTab? tab;

  @override
  bool operator ==(Object other) =>
      other is LastShown && other.viewId == viewId && other.tab == tab;

  @override
  int get hashCode => Object.hash(viewId, tab);
}
