import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/models/swimlane.dart';
import 'package:weaver/features/board/models/work_item_card.dart';
import 'package:weaver/features/board/views/swimlane/swimlane_layout.dart';
import 'package:weaver/features/board/views/swimlane/swimlane_view.dart';
import 'package:weaver/features/board/views/swimlane/widgets/card_drop_zones.dart';
import 'package:weaver/features/board/views/swimlane/widgets/grid_row_box.dart';
import 'package:weaver/features/board/views/swimlane/widgets/status_column.dart';
import 'package:weaver/features/board/views/swimlane/widgets/swimlane_label.dart';
import 'package:weaver/features/board/widgets/board_card.dart';
import 'package:weaver/shared/models/work_item_status.dart';

final String _longTitle = List.filled(40, 'word').join(' ');

Widget _board(
  double width, {
  double textScale = 1,
  List<WorkItemCard> extraLaneACards = const [],
  CardCreateCallback? onCardCreated,
  bool compactCards = false,
}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: Scaffold(
      body: SingleChildScrollView(
        child: SwimlaneView(
          width: width,
          statuses: const [
            WorkItemStatus(id: 'todo', name: 'To Do', order: 0),
            WorkItemStatus(id: 'done', name: 'Done', order: 1),
          ],
          swimlaneListenables: [
            ValueNotifier(
              Swimlane(
                parentId: 'lane-a',
                title: 'Lane A',
                cards: [
                  WorkItemCard(
                    id: 'long',
                    number: 1,
                    title: _longTitle,
                    parentId: 'lane-a',
                    statusId: 'todo',
                    startDate: DateTime(2026, 9, 1),
                    endDate: DateTime(2026, 9, 30),
                    tags: const ['urgent', 'design', 'backend'],
                  ),
                  ...extraLaneACards,
                ],
              ),
            ),
            ValueNotifier(
              const Swimlane(parentId: 'lane-b', title: 'Lane B', cards: []),
            ),
          ],
          onCardDropped: (_, _, {beforeCardId}) async {},
          onCardCreated: onCardCreated ?? (_, _, _) async => true,
          onCardReparented: (_, _) async {},
          onCardDetailsOpened: (_) {},
          onSwimlaneLabelTapped: (_) {},
          onAssignRequested: (_, _) {},
          onAddTagsRequested: (_, _) {},
          cardVisible: (_) => true,
          cardComparator: null,
          assigneeInitialFor: (_) => null,
          typeColorFor: (_) => null,
          collapsedSwimlaneIds: const {},
          onToggleSwimlaneCollapsed: (_) {},
          onToggleAllSwimlanesCollapsed: () {},
          compactCards: compactCards,
        ),
      ),
    ),
  ),
);

void main() {
  for (final (label, width, scale) in [
    ('narrow', 400.0, 1.0),
    ('wide', 1280.0, 1.0),
    ('wide with large text', 1280.0, 1.5),
  ]) {
    testWidgets('a long title stays inside its card and lane ($label)', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_board(width, textScale: scale));

      // A RenderFlex overflow would be reported here.
      expect(tester.takeException(), isNull);
      final cardRect = tester.getRect(find.byType(BoardCard));
      final laneRow = find.ancestor(
        of: find.byType(BoardCard),
        matching: find.byType(GridRowBox),
      );
      expect(
        cardRect.bottom,
        lessThanOrEqualTo(tester.getRect(laneRow).bottom),
      );
    });
  }

  testWidgets('cards sit cardGridSpacing apart and from their cell edge', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _board(
        1280,
        extraLaneACards: const [
          WorkItemCard(
            id: 'second',
            number: 2,
            title: 'Second',
            parentId: 'lane-a',
            statusId: 'todo',
          ),
        ],
      ),
    );

    final cards = find.byType(BoardCard);
    final first = tester.getRect(cards.at(0));
    final second = tester.getRect(cards.at(1));
    final laneRow = tester.getRect(
      find.ancestor(of: cards.at(0), matching: find.byType(GridRowBox)),
    );
    expect(second.left - first.right, cardGridSpacing);
    expect(first.top - laneRow.top, statusColumnMargin + cardGridSpacing);
  });

  testWidgets("a cell's + creates under its lane, in its column's status", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final created = <(String, String, String)>[];
    await tester.pumpWidget(
      _board(
        1280,
        onCardCreated: (laneId, statusId, title) async {
          created.add((laneId, statusId, title));
          return true;
        },
      ),
    );

    // Lane B's cells come after lane A's: To Do, then Done.
    await tester.tap(find.byTooltip('Add to Done').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Paint the shed');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(created, [('lane-b', 'done', 'Paint the shed')]);
  });

  for (final (label, width, expectedLabelWidth) in [
    ('phone', 400.0, narrowLaneLabelWidth),
    ('wide', 1280.0, wideLaneLabelWidth),
  ]) {
    testWidgets('lane titles are $expectedLabelWidth wide ($label)', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_board(width));

      final labelRect = tester.getRect(find.byType(SwimlaneLabel).first);
      final firstCell = tester.getRect(find.byType(StatusColumn).first);
      expect(labelRect.width, lessThanOrEqualTo(expectedLabelWidth));
      expect(firstCell.left, expectedLabelWidth);
    });

    testWidgets('a long lane title still fits its row ($label)', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SwimlaneView(
                width: width,
                statuses: const [
                  WorkItemStatus(id: 'todo', name: 'To Do', order: 0),
                ],
                swimlaneListenables: [
                  ValueNotifier(
                    Swimlane(
                      parentId: 'lane',
                      title: _longTitle,
                      cards: const [],
                    ),
                  ),
                ],
                onCardDropped: (_, _, {beforeCardId}) async {},
                onCardCreated: (_, _, _) async => true,
                onCardReparented: (_, _) async {},
                onCardDetailsOpened: (_) {},
                onSwimlaneLabelTapped: (_) {},
                onAssignRequested: (_, _) {},
                onAddTagsRequested: (_, _) {},
                cardVisible: (_) => true,
                cardComparator: null,
                assigneeInitialFor: (_) => null,
                typeColorFor: (_) => null,
                collapsedSwimlaneIds: const {},
                onToggleSwimlaneCollapsed: (_) {},
                onToggleAllSwimlanesCollapsed: () {},
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final labelRow = find.ancestor(
        of: find.byType(SwimlaneLabel),
        matching: find.byType(GridRowBox),
      );
      final cellRow = find.ancestor(
        of: find.byType(StatusColumn),
        matching: find.byType(GridRowBox),
      );
      expect(
        tester.getSize(labelRow).height,
        tester.getSize(cellRow.first).height,
      );
    });
  }

  testWidgets('the status header row is headerRowHeight tall', (tester) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_board(1280));

    final headerRow = find.ancestor(
      of: find.text('To Do'),
      matching: find.byType(GridRowBox),
    );
    expect(tester.getSize(headerRow).height, headerRowHeight);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a grid line separates lane titles from the status columns', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_board(1280));

    final separator = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.position == DecorationPosition.foreground &&
          widget.decoration ==
              const BoxDecoration(
                border: Border(right: BorderSide(color: gridLineColor)),
              ),
    );
    expect(separator, findsOneWidget);
    final separatorRect = tester.getRect(separator);
    expect(separatorRect.right, wideLaneLabelWidth);
    // It runs the board's full height: header row plus every lane.
    final board = tester.getRect(find.byType(SwimlaneView));
    expect(separatorRect.height, board.height);
  });

  group('compact cards', () {
    const second = WorkItemCard(
      id: 'second',
      number: 2,
      title: 'Second',
      parentId: 'lane-a',
      statusId: 'todo',
    );

    testWidgets('stack one per row across the cell', (tester) async {
      tester.view.physicalSize = const Size(844, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _board(844, compactCards: true, extraLaneACards: const [second]),
      );

      expect(tester.takeException(), isNull);
      final cards = find.byType(BoardCard);
      final first = tester.getRect(cards.at(0));
      final next = tester.getRect(cards.at(1));
      expect(next.left, first.left);
      expect(next.top - first.bottom, cardGridSpacing);
      final cell = tester.getRect(
        find.ancestor(of: cards.at(0), matching: find.byType(StatusColumn)),
      );
      expect(first.width, cell.width - statusColumnChrome);
      expect(tester.widget<BoardCard>(cards.at(0)).compact, isTrue);
    });

    testWidgets('leave a free row below the last card for the +', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(844, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _board(844, compactCards: true, extraLaneACards: const [second]),
      );

      final cardHeight = tester.getSize(find.byType(BoardCard).first).height;
      final laneRow = find.ancestor(
        of: find.byType(BoardCard).first,
        matching: find.byType(GridRowBox),
      );
      // Two cards and the free slot: three rows.
      expect(
        tester.getSize(laneRow).height,
        moreOrLessEquals(
          3 * cardHeight + 2 * cardGridSpacing + statusColumnChrome,
        ),
      );
    });

    testWidgets('split their drop zones above and below', (tester) async {
      tester.view.physicalSize = const Size(844, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_board(844, compactCards: true));

      final zones = tester.widget<CardDropZones>(
        find.byType(CardDropZones).first,
      );
      expect(zones.direction, Axis.vertical);
    });

    testWidgets('full cards still sit two to a row', (tester) async {
      tester.view.physicalSize = const Size(1280, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_board(1280, extraLaneACards: const [second]));

      final cards = find.byType(BoardCard);
      expect(tester.getRect(cards.at(1)).top, tester.getRect(cards.at(0)).top);
      expect(
        tester
            .widget<CardDropZones>(find.byType(CardDropZones).first)
            .direction,
        Axis.horizontal,
      );
    });
  });
}
