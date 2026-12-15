import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/views/header/status_filter_bar.dart';
import 'package:weaver/shared/models/work_item_status.dart';

const _statuses = [
  WorkItemStatus(id: 'todo', name: 'To do', order: 0),
  WorkItemStatus(id: 'done', name: 'Done', order: 1),
];

void main() {
  late List<String> toggled;

  setUp(() => toggled = []);

  Future<void> pumpBar(WidgetTester tester, {required bool enabled}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatusFilterBar(
              statuses: _statuses,
              hiddenStatusIds: const {'done'},
              onToggle: toggled.add,
              enabled: enabled,
            ),
          ),
        ),
      );

  FilterChip chip(WidgetTester tester, String name) =>
      tester.widget<FilterChip>(find.widgetWithText(FilterChip, name));

  testWidgets('toggles a column while enabled', (tester) async {
    await pumpBar(tester, enabled: true);

    await tester.tap(find.text('To do'));

    expect(toggled, ['todo']);
    expect(find.text('Spaces shown have different columns'), findsNothing);
  });

  testWidgets('greys out its columns and says why while disabled', (
    tester,
  ) async {
    await pumpBar(tester, enabled: false);

    await tester.tap(find.text('To do'), warnIfMissed: false);

    expect(toggled, isEmpty);
    expect(chip(tester, 'To do').isEnabled, isFalse);
    expect(chip(tester, 'Done').isEnabled, isFalse);
    expect(find.text('Spaces shown have different columns'), findsOneWidget);
  });
}
