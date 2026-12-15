import 'package:weaver/features/board/models/last_shown.dart';
import 'package:weaver/features/board/models/saved_view.dart';
import 'package:weaver/features/board/views/board_tab.dart';

/// The tab to open [opened] on at launch: the remembered tab, since that's
/// where the user left off; the View's own layout when only the View was
/// remembered; and Swim Lanes when nothing was, on any screen size.
BoardTab launchTab(LastShown? remembered, SavedView opened) {
  if (remembered == null) return BoardTab.swimLanes;
  return remembered.tab ?? BoardTab.showing(opened.definition.layout);
}
