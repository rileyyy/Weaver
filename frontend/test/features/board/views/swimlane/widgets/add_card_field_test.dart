import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/views/swimlane/widgets/add_card_field.dart';

void main() {
  late List<String> submitted;
  late Future<bool> Function(String title) onSubmitted;

  setUp(() {
    submitted = [];
    onSubmitted = (title) async {
      submitted.add(title);
      return true;
    };
  });

  Future<void> pumpField(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            const TextField(key: Key('elsewhere')),
            SizedBox(
              width: 200,
              height: 100,
              child: AddCardField(
                width: 160,
                height: 80,
                statusName: 'To Do',
                onSubmitted: (title) => onSubmitted(title),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Finder titleField() => find.descendant(
    of: find.byType(AddCardField),
    matching: find.byType(TextField),
  );

  Future<void> open(WidgetTester tester) async {
    await pumpField(tester);
    await tester.tap(find.byTooltip('Add to To Do'));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, String text) async {
    await tester.enterText(titleField(), text);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
  }

  testWidgets('shows only a + until tapped', (tester) async {
    await pumpField(tester);

    expect(find.byTooltip('Add to To Do'), findsOneWidget);
    expect(titleField(), findsNothing);
  });

  testWidgets('Enter creates the trimmed title and stays open, empty', (
    tester,
  ) async {
    await open(tester);

    await submit(tester, '  Paint the shed  ');

    expect(submitted, ['Paint the shed']);
    expect(titleField(), findsOneWidget);
    expect(tester.widget<TextField>(titleField()).controller!.text, isEmpty);
    expect(tester.widget<TextField>(titleField()).focusNode!.hasFocus, isTrue);
  });

  testWidgets('a failed create keeps the text to try again', (tester) async {
    onSubmitted = (title) async => false;
    await open(tester);

    await submit(tester, 'Paint the shed');

    expect(
      tester.widget<TextField>(titleField()).controller!.text,
      'Paint the shed',
    );
  });

  testWidgets('Enter on an empty title closes without creating', (
    tester,
  ) async {
    await open(tester);

    await submit(tester, '   ');

    expect(submitted, isEmpty);
    expect(titleField(), findsNothing);
  });

  testWidgets('Escape closes without creating', (tester) async {
    await open(tester);
    await tester.enterText(titleField(), 'Paint the shed');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(submitted, isEmpty);
    expect(titleField(), findsNothing);
  });

  testWidgets('leaving an empty field closes it; typed text keeps it open', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byKey(const Key('elsewhere')));
    await tester.pumpAndSettle();
    expect(titleField(), findsNothing);

    await tester.tap(find.byTooltip('Add to To Do'));
    await tester.pumpAndSettle();
    await tester.enterText(titleField(), 'Paint the shed');
    await tester.tap(find.byKey(const Key('elsewhere')));
    await tester.pumpAndSettle();
    expect(titleField(), findsOneWidget);
  });

  testWidgets('a second Enter while saving creates nothing more', (
    tester,
  ) async {
    final gate = Completer<bool>();
    onSubmitted = (title) {
      submitted.add(title);
      return gate.future;
    };
    await open(tester);

    await tester.enterText(titleField(), 'Paint the shed');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    gate.complete(true);
    await tester.pumpAndSettle();

    expect(submitted, ['Paint the shed']);
  });
}
