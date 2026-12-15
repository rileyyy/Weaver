import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/data/last_shown_tracker.dart';
import 'package:weaver/features/board/models/last_shown.dart';
import 'package:weaver/features/board/views/board_tab.dart';
import 'package:weaver/shared/data/current_user.dart';

import '../fakes/in_memory_last_shown_store.dart';

class _SignedInAs implements CurrentUser {
  _SignedInAs(this.currentUserId);

  @override
  String? currentUserId;
}

void main() {
  late InMemoryLastShownStore store;

  setUp(() => store = InMemoryLastShownStore());

  test('recalls what was remembered for the same user', () async {
    await LastShownTracker(
      store,
      _SignedInAs('ann'),
    ).remember(const LastShown(viewId: 'tree', tab: BoardTab.roadmap));

    expect(
      await LastShownTracker(store, _SignedInAs('ann')).recall(),
      const LastShown(viewId: 'tree', tab: BoardTab.roadmap),
    );
  });

  test('another user on the same device recalls nothing', () async {
    await LastShownTracker(
      store,
      _SignedInAs('ann'),
    ).remember(const LastShown(viewId: 'tree', tab: BoardTab.roadmap));

    expect(await LastShownTracker(store, _SignedInAs('bob')).recall(), isNull);
  });

  test('with nobody signed in, nothing is recalled or remembered', () async {
    final tracker = LastShownTracker(store, _SignedInAs(null));

    await tracker.remember(const LastShown(viewId: 'tree'));

    expect(await tracker.recall(), isNull);
    expect(store.writes, 0);
  });

  test('only writes when the View or tab changed', () async {
    final tracker = LastShownTracker(store, _SignedInAs('ann'));

    await tracker.remember(
      const LastShown(viewId: 'tree', tab: BoardTab.agenda),
    );
    await tracker.remember(
      const LastShown(viewId: 'tree', tab: BoardTab.agenda),
    );
    expect(store.writes, 1);

    await tracker.remember(
      const LastShown(viewId: 'tree', tab: BoardTab.trash),
    );
    expect(store.writes, 2);
  });

  test('recalling what is stored does not write it back', () async {
    store.byUser['ann'] = const LastShown(viewId: 'tree');
    final tracker = LastShownTracker(store, _SignedInAs('ann'));

    await tracker.remember((await tracker.recall())!);

    expect(store.writes, 0);
  });
}
