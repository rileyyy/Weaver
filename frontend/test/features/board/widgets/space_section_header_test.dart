import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/widgets/space_section_header.dart';
import 'package:weaver/shared/models/space.dart';

const _space = Space(id: 'admin', name: 'Administration');

Future<void> _pump(WidgetTester tester, SpaceSectionHeader header) =>
    tester.pumpWidget(MaterialApp(home: Scaffold(body: header)));

void main() {
  testWidgets('has no chevron for layouts that cannot collapse a Space', (
    tester,
  ) async {
    var taps = 0;
    await _pump(tester, SpaceSectionHeader(space: _space, onTap: () => taps++));

    expect(find.byType(IconButton), findsNothing);
    await tester.tap(find.text('Administration'));
    expect(taps, 1);
  });

  testWidgets('points the chevron down and offers to collapse while open', (
    tester,
  ) async {
    await _pump(
      tester,
      SpaceSectionHeader(space: _space, onTap: () {}, onToggleCollapsed: () {}),
    );

    expect(find.byIcon(Icons.expand_more), findsOneWidget);
    expect(find.byTooltip('Collapse Administration'), findsOneWidget);
  });

  testWidgets('points the chevron right and offers to expand while collapsed', (
    tester,
  ) async {
    await _pump(
      tester,
      SpaceSectionHeader(
        space: _space,
        onTap: () {},
        collapsed: true,
        onToggleCollapsed: () {},
      ),
    );

    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    expect(find.byTooltip('Expand Administration'), findsOneWidget);
  });

  testWidgets('tapping the chevron toggles without opening the Space', (
    tester,
  ) async {
    var opened = 0;
    var toggled = 0;
    await _pump(
      tester,
      SpaceSectionHeader(
        space: _space,
        onTap: () => opened++,
        onToggleCollapsed: () => toggled++,
      ),
    );

    await tester.tap(find.byIcon(Icons.expand_more));
    expect(toggled, 1);
    expect(opened, 0);

    await tester.tap(find.text('Administration'));
    expect(opened, 1);
    expect(toggled, 1);
  });
}
