import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/models/last_shown.dart';
import 'package:weaver/features/board/models/saved_view.dart';
import 'package:weaver/features/board/models/view_definition.dart';
import 'package:weaver/features/board/models/view_layout.dart';
import 'package:weaver/features/board/state/launch_tab.dart';
import 'package:weaver/features/board/views/board_tab.dart';

const _roadmapView = SavedView(
  id: 'plans',
  definition: ViewDefinition(name: 'Plans', layout: ViewLayout.roadmap),
);

void main() {
  test('with nothing remembered, Swim Lanes whatever the layout', () {
    expect(launchTab(null, _roadmapView), BoardTab.swimLanes);
  });

  test("a remembered tab beats the View's layout", () {
    expect(
      launchTab(
        const LastShown(viewId: 'plans', tab: BoardTab.trash),
        _roadmapView,
      ),
      BoardTab.trash,
    );
  });

  test("a View remembered without a tab opens in the View's layout", () {
    expect(
      launchTab(const LastShown(viewId: 'plans'), _roadmapView),
      BoardTab.roadmap,
    );
  });
}
