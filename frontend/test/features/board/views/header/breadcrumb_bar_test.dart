import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/models/scope_crumb.dart';
import 'package:weaver/features/board/views/header/widgets/breadcrumb_bar.dart';

Widget _bar({
  required List<ScopeCrumb> breadcrumbs,
  List<ScopeCrumb> drillDownTargets = const [],
  List<int>? selected,
  List<ScopeCrumb>? drilled,
  Widget? leading,
}) => MaterialApp(
  home: Scaffold(
    body: BreadcrumbBar(
      breadcrumbs: breadcrumbs,
      onSelect: (index) async => selected?.add(index),
      drillDownHeading: 'Lanes in Board',
      drillDownTargets: drillDownTargets,
      leading: leading,
      onDrillDown: (target) async => drilled?.add(target),
    ),
  ),
);

void main() {
  const board = ScopeCrumb(id: null, title: 'Board');
  const project = ScopeCrumb(id: 'project', title: 'Project');
  const other = ScopeCrumb(id: 'other', title: 'Other');

  testWidgets('the › after the last crumb drills into the chosen lane', (
    tester,
  ) async {
    final drilled = <ScopeCrumb>[];
    await tester.pumpWidget(
      _bar(
        breadcrumbs: const [board],
        drillDownTargets: const [project, other],
        drilled: drilled,
      ),
    );

    await tester.tap(find.byTooltip('Lanes in Board'));
    await tester.pumpAndSettle();
    // The heading names what's listed, and can't be picked.
    expect(find.text('Lanes in Board'), findsWidgets);
    await tester.tap(find.text('Other').last);
    await tester.pumpAndSettle();

    expect(drilled, [other]);
  });

  testWidgets("the current crumb's name opens nothing", (tester) async {
    await tester.pumpWidget(
      _bar(breadcrumbs: const [board], drillDownTargets: const [other]),
    );

    await tester.tap(find.text('Board'));
    await tester.pumpAndSettle();

    expect(find.text('Other'), findsNothing);
  });

  testWidgets('there is no › without anything below', (tester) async {
    await tester.pumpWidget(_bar(breadcrumbs: const [board]));

    expect(find.byType(PopupMenuButton<ScopeCrumb>), findsNothing);
    expect(find.text('Board'), findsOneWidget);
  });

  testWidgets('the leading widget comes before the first crumb', (
    tester,
  ) async {
    await tester.pumpWidget(
      _bar(
        breadcrumbs: const [board, project],
        leading: const Icon(Icons.view_quilt_outlined),
      ),
    );

    expect(
      tester.getRect(find.byIcon(Icons.view_quilt_outlined)).right,
      lessThanOrEqualTo(tester.getRect(find.text('Board')).left),
    );
  });

  testWidgets('tapping an earlier crumb navigates back to it', (tester) async {
    final selected = <int>[];
    await tester.pumpWidget(
      _bar(
        breadcrumbs: const [board, project],
        drillDownTargets: const [other],
        selected: selected,
      ),
    );

    await tester.tap(find.text('Board'));
    await tester.pumpAndSettle();

    expect(selected, [0]);
  });
}
