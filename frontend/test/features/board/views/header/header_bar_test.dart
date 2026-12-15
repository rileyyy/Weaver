import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/models/scope_crumb.dart';
import 'package:weaver/features/board/views/board_tab.dart';
import 'package:weaver/features/board/views/header/header_bar.dart';

const _phone = Size(360, 800);
const _desktop = Size(1280, 800);

class _Harness {
  final searches = <String>[];
  final selectedCrumbs = <int>[];
  final drilled = <ScopeCrumb>[];
  final searchController = TextEditingController();
  var filtersOpened = 0;
}

Future<_Harness> _pump(
  WidgetTester tester, {
  required Size size,
  List<ScopeCrumb> breadcrumbs = const [
    ScopeCrumb(id: null, title: 'All Spaces'),
    ScopeCrumb(id: 'space', title: 'Home'),
  ],
  bool filtersActive = false,
  String initialSearch = '',
  List<ScopeCrumb> drillDownTargets = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final harness = _Harness()..searchController.text = initialSearch;
  addTearDown(harness.searchController.dispose);
  final tabs = TabController(
    length: BoardTab.values.length,
    vsync: const TestVSync(),
  );
  addTearDown(tabs.dispose);

  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            HeaderBar(
              isNarrow: size.width < 760,
              viewMenu: const Text('View menu'),
              breadcrumbs: breadcrumbs,
              onSelectBreadcrumb: (index) async =>
                  harness.selectedCrumbs.add(index),
              drillDownHeading: 'Lanes in Home',
              drillDownTargets: drillDownTargets,
              onDrillDown: (target) async => harness.drilled.add(target),
              searchController: harness.searchController,
              onSearchChanged: harness.searches.add,
              filtersActive: filtersActive,
              onOpenFilters: () => harness.filtersOpened++,
              onLogout: () {},
              tabController: tabs,
            ),
            Expanded(
              child: TabBarView(
                controller: tabs,
                children: [
                  for (final tab in BoardTab.values) Text('${tab.label} body'),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  return harness;
}

void main() {
  group('on a phone', () {
    testWidgets('starts collapsed to one row with no tab bar or title', (
      tester,
    ) async {
      await _pump(tester, size: _phone);

      expect(find.byTooltip('Expand header'), findsOneWidget);
      expect(find.byType(TabBar), findsNothing);
      expect(find.text('Weaver'), findsNothing);
      expect(find.text('Home'), findsOneWidget);
      expect(tester.getSize(find.byType(HeaderBar)).height, lessThan(64));
      expect(tester.takeException(), isNull);
    });

    testWidgets('expands to the View menu, breadcrumb and tabs, still '
        'without the title', (tester) async {
      await _pump(tester, size: _phone);

      await tester.tap(find.byTooltip('Expand header'));
      await tester.pumpAndSettle();

      expect(find.text('View menu'), findsOneWidget);
      expect(find.text('All Spaces'), findsOneWidget);
      expect(find.byType(TabBar), findsOneWidget);
      expect(find.text('Weaver'), findsNothing);
      expect(find.byTooltip('Collapse header'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('search is an icon that opens a focused field', (tester) async {
      await _pump(tester, size: _phone);
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.autofocus, isTrue);
      expect(find.text('Home'), findsNothing, reason: 'the field replaces it');
    });

    testWidgets('closing the field clears the search', (tester) async {
      final harness = await _pump(tester, size: _phone);
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'tax');

      await tester.tap(find.byTooltip('Close search'));
      await tester.pumpAndSettle();

      expect(harness.searchController.text, isEmpty);
      expect(harness.searches.last, '');
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('a search in effect keeps the field showing', (tester) async {
      await _pump(tester, size: _phone, initialSearch: 'tax');

      expect(find.byType(TextField), findsOneWidget);
      expect(find.byTooltip('Search'), findsNothing);
    });

    testWidgets('the expanded header has room for a search on a 360px '
        'phone', (tester) async {
      await _pump(tester, size: _phone, initialSearch: 'tax');

      await tester.tap(find.byTooltip('Expand header'));
      await tester.pumpAndSettle();

      expect(find.byType(TextField), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('on a wide screen', () {
    testWidgets('starts expanded with the title, search field and tabs', (
      tester,
    ) async {
      await _pump(tester, size: _desktop);

      expect(find.text('Weaver'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(TabBar), findsOneWidget);
    });

    testWidgets('collapses to one row', (tester) async {
      await _pump(tester, size: _desktop);

      await tester.tap(find.byTooltip('Collapse header'));
      await tester.pumpAndSettle();

      expect(find.byType(TabBar), findsNothing);
      expect(find.text('Weaver'), findsNothing);
      expect(find.byTooltip('Expand header'), findsOneWidget);
    });
  });

  group('collapsed', () {
    testWidgets('the tab menu switches tabs and shows the open one', (
      tester,
    ) async {
      await _pump(tester, size: _phone);

      await tester.tap(find.byTooltip('Tab: Swim Lanes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hierarchy').last);
      await tester.pumpAndSettle();

      expect(find.text('Hierarchy body'), findsOneWidget);
      expect(find.byTooltip('Tab: Hierarchy'), findsOneWidget);
    });

    testWidgets('the up arrow goes to the parent scope', (tester) async {
      final harness = await _pump(tester, size: _phone);

      await tester.tap(find.byTooltip('Up to All Spaces'));

      expect(harness.selectedCrumbs, [0]);
    });

    testWidgets('there is no up arrow at the top scope', (tester) async {
      await _pump(
        tester,
        size: _phone,
        breadcrumbs: const [ScopeCrumb(id: null, title: 'All Spaces')],
      );

      expect(find.byIcon(Icons.arrow_upward), findsNothing);
    });

    testWidgets('shows nothing for the scope before the board loads', (
      tester,
    ) async {
      await _pump(tester, size: _phone, breadcrumbs: const []);

      expect(tester.takeException(), isNull);
      expect(find.byTooltip('Expand header'), findsOneWidget);
    });
  });

  for (final (label, size) in [('phone', _phone), ('wide', _desktop)]) {
    testWidgets('the Filters button is marked while filters are active '
        '($label)', (tester) async {
      final harness = await _pump(tester, size: size, filtersActive: true);

      final badge = tester.widget<Badge>(
        find.ancestor(
          of: find.byIcon(Icons.filter_list),
          matching: find.byType(Badge),
        ),
      );
      expect(badge.isLabelVisible, isTrue);
      await tester.tap(find.byIcon(Icons.filter_list));
      expect(harness.filtersOpened, 1);
    });
  }

  testWidgets('the Filters button is unmarked with no active filter', (
    tester,
  ) async {
    await _pump(tester, size: _desktop);

    final badge = tester.widget<Badge>(
      find.ancestor(
        of: find.byIcon(Icons.filter_list),
        matching: find.byType(Badge),
      ),
    );
    expect(badge.isLabelVisible, isFalse);
  });

  for (final (label, size) in [('phone', _phone), ('wide', _desktop)]) {
    testWidgets('the View menu leads the trail and the View name shows '
        'once, expanded ($label)', (tester) async {
      await _pump(tester, size: size);
      if (size == _phone) {
        await tester.tap(find.byTooltip('Expand header'));
        await tester.pumpAndSettle();
      }

      expect(find.text('All Spaces'), findsOneWidget);
      expect(
        tester.getRect(find.text('View menu')).right,
        lessThanOrEqualTo(tester.getRect(find.text('All Spaces')).left),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the › drills one level down ($label)', (tester) async {
      const lane = ScopeCrumb(id: 'lane', title: 'Garden');
      final harness = await _pump(
        tester,
        size: size,
        drillDownTargets: const [lane],
      );

      await tester.tap(find.byTooltip('Lanes in Home'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Garden'));
      await tester.pumpAndSettle();

      expect(harness.drilled, [lane]);
    });
  }
}
