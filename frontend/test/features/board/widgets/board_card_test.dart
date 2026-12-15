import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/models/work_item_card.dart';
import 'package:weaver/features/board/widgets/add_tag_button.dart';
import 'package:weaver/features/board/widgets/assignee_avatar.dart';
import 'package:weaver/features/board/widgets/board_card.dart';
import 'package:weaver/features/board/widgets/dependency_conflict_badge.dart';
import 'package:weaver/features/board/widgets/tag_badge_row.dart';
import 'package:weaver/shared/models/work_item_blocker.dart';

Widget _card({
  bool compact = false,
  String title = 'Setup CI',
  double height = 120,
  Color? typeColor,
  VoidCallback? onOpenDetails,
  VoidCallback? onAddTagTapped,
  List<WorkItemBlocker> blockedBy = const [],
}) => MaterialApp(
  home: Scaffold(
    body: SizedBox(
      width: 208,
      child: BoardCard(
        card: WorkItemCard(
          id: 'card-1',
          number: 12,
          title: title,
          parentId: 'lane-1',
          statusId: 'done',
          blockedBy: blockedBy,
          startDate: DateTime(2026, 9, 1),
          tags: const ['urgent'],
        ),
        height: height,
        compact: compact,
        assigneeInitial: null,
        typeColor: typeColor,
        onOpenDetails: onOpenDetails ?? () {},
        onAssignTapped: () {},
        onAddTagTapped: onAddTagTapped ?? () {},
      ),
    ),
  ),
);

/// The colour of the bar along the card's left edge.
Color? _barColor(WidgetTester tester) {
  final row = find.descendant(
    of: find.byType(Card),
    matching: find.byType(Row),
  );
  final bar = find.descendant(of: row.first, matching: find.byType(Container));
  return tester.widget<Container>(bar.first).color;
}

void main() {
  testWidgets(
    'tapping the add button adds a tag instead of opening the details',
    (tester) async {
      var addTaps = 0;
      var detailOpens = 0;
      await tester.pumpWidget(
        _card(
          onOpenDetails: () => detailOpens++,
          onAddTagTapped: () => addTaps++,
        ),
      );

      await tester.tap(find.byType(AddTagButton));
      await tester.pump(const Duration(seconds: 1));

      expect(addTaps, 1);
      expect(detailOpens, 0);
    },
  );

  testWidgets("the left bar shows the card's type colour", (tester) async {
    await tester.pumpWidget(_card(typeColor: const Color(0xFFD81B60)));

    expect(_barColor(tester), const Color(0xFFD81B60));
  });

  testWidgets('a card without a type gets a neutral bar', (tester) async {
    await tester.pumpWidget(_card());

    final context = tester.element(find.byType(BoardCard));
    expect(_barColor(tester), Theme.of(context).colorScheme.outline);
  });

  testWidgets('a conflicting blocker shows the conflict badge', (tester) async {
    await tester.pumpWidget(
      _card(
        blockedBy: const [
          WorkItemBlocker(
            id: 'drywall',
            number: 4,
            title: 'Drywall',
            conflicts: true,
          ),
        ],
      ),
    );

    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
  });

  testWidgets('a blocker without a conflict shows no badge', (tester) async {
    await tester.pumpWidget(
      _card(
        blockedBy: const [
          WorkItemBlocker(
            id: 'drywall',
            number: 4,
            title: 'Drywall',
            conflicts: false,
          ),
        ],
      ),
    );

    expect(find.byType(DependencyConflictBadge), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
  });

  testWidgets('tapping the conflict badge does not open the details', (
    tester,
  ) async {
    var detailOpens = 0;
    await tester.pumpWidget(
      _card(
        onOpenDetails: () => detailOpens++,
        blockedBy: const [
          WorkItemBlocker(
            id: 'drywall',
            number: 4,
            title: 'Drywall',
            conflicts: true,
          ),
        ],
      ),
    );

    await tester.tap(find.byIcon(Icons.warning_amber_rounded));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Starts before #4 Drywall ends'), findsOneWidget);
    expect(detailOpens, 0);
    await tester.pump(const Duration(seconds: 2));
  });

  /// The line the id text sits on, whose middle the trophy should share.
  Rect idLine(WidgetTester tester) => tester.getRect(
    find.byWidgetPredicate(
      (widget) =>
          widget is RichText && widget.text.toPlainText().contains('#12'),
    ),
  );

  for (final compact in [false, true]) {
    testWidgets('the trophy is centred on the id line (compact: $compact)', (
      tester,
    ) async {
      await tester.pumpWidget(_card(compact: compact));

      final trophy = tester.getRect(find.byIcon(Icons.emoji_events));
      expect(
        trophy.center.dy,
        moreOrLessEquals(idLine(tester).center.dy, epsilon: 1),
      );
    });
  }

  testWidgets('the full card lines its id up with the first title line', (
    tester,
  ) async {
    await tester.pumpWidget(_card());

    final title = tester.getRect(find.text('Setup CI'));
    expect(idLine(tester).top, moreOrLessEquals(title.top, epsilon: 1));
  });

  group('compact', () {
    testWidgets('puts the id on its own row above the title', (tester) async {
      await tester.pumpWidget(_card(compact: true));

      final title = tester.getRect(find.text('Setup CI'));
      expect(idLine(tester).bottom, lessThanOrEqualTo(title.top));
    });

    testWidgets('leaves out the avatar, tags and dates', (tester) async {
      await tester.pumpWidget(_card(compact: true));

      expect(find.byType(AssigneeAvatar), findsNothing);
      expect(find.byType(TagBadgeRow), findsNothing);
      expect(find.textContaining('From '), findsNothing);
    });

    testWidgets('the full card keeps them', (tester) async {
      await tester.pumpWidget(_card());

      expect(find.byType(AssigneeAvatar), findsOneWidget);
      expect(find.byType(TagBadgeRow), findsOneWidget);
      expect(find.textContaining('From '), findsOneWidget);
    });

    testWidgets('fits a long title in minHeight', (tester) async {
      late double minHeight;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              minHeight = BoardCard.minHeight(context, compact: true);
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(
        _card(
          compact: true,
          height: minHeight,
          title: List.filled(30, 'word').join(' '),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(BoardCard)).height, minHeight);
    });

    testWidgets('is shorter than a full card', (tester) async {
      late BuildContext context;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (built) {
              context = built;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(
        BoardCard.minHeight(context, compact: true),
        lessThan(BoardCard.minHeight(context, compact: false)),
      );
    });
  });
}
