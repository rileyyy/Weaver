import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/board_view_model.dart';
import 'package:weaver/features/board/models/card_sort_option.dart';
import 'package:weaver/features/board/views/header/widgets/filter_section.dart';
import 'package:weaver/features/board/views/header/widgets/filters_dialog.dart';
import 'package:weaver/shared/data/work_item_store.dart';
import 'package:weaver/shared/models/space.dart';

import '../../../fakes/fake_board_repository.dart';
import '../../../fakes/fake_view_repository.dart';

const _phone = Size(390, 844);
const _desktop = Size(1280, 800);

const _spaces = [
  Space(id: 'home', name: 'Home'),
  Space(id: 'village', name: 'Village'),
  Space(id: 'work', name: 'Work'),
];

const _columns = ['To do', 'Doing', 'Waiting', 'Done'];

/// Enough Spaces, columns and tags that the Spaces and Show columns
/// sections wrap onto several rows. [extraColumn] is added to the last
/// Space's columns.
Future<BoardViewModel> _crowdedBoard({String? extraColumn}) async {
  final viewModel = BoardViewModel(
    FakeBoardRepository(
      spaces: _spaces,
      statusNamesBySpace: {
        for (final space in _spaces) space.id: _columns,
        if (extraColumn != null) _spaces.last.id: [..._columns, extraColumn],
      },
      tags: const ['garden', 'errands', 'outside'],
    ),
    WorkItemStore(),
    FakeViewRepository(),
  );
  await viewModel.load();
  return viewModel;
}

Future<BoardViewModel> _openDialog(
  WidgetTester tester,
  Size size, {
  String? extraColumn,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final viewModel = await _crowdedBoard(extraColumn: extraColumn);
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => FiltersDialog(viewModel: viewModel),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  return viewModel;
}

List<FilterSection> _sections(WidgetTester tester) =>
    tester.widgetList<FilterSection>(find.byType(FilterSection)).toList();

void main() {
  for (final (name, size) in [('phone', _phone), ('desktop', _desktop)]) {
    group('on a $name', () {
      testWidgets('lays out without overflowing', (tester) async {
        await _openDialog(tester, size);

        expect(tester.takeException(), isNull);
        expect(_sections(tester), hasLength(7));
      });

      testWidgets('puts every section title on a row above its options', (
        tester,
      ) async {
        await _openDialog(tester, size);

        for (final section in _sections(tester)) {
          final title = tester.getRect(
            find.descendant(
              of: find.byWidget(section),
              matching: find.text(section.title),
            ),
          );
          final options = tester.getRect(find.byWidget(section.child));
          expect(
            title.bottom,
            lessThanOrEqualTo(options.top),
            reason: section.title,
          );
          expect(title.left, options.left, reason: section.title);
        }
      });

      testWidgets('spaces its sections evenly', (tester) async {
        await _openDialog(tester, size);

        final rects = [
          for (final section in _sections(tester))
            tester.getRect(find.byWidget(section)),
        ];
        final gaps = {
          for (var i = 1; i < rects.length; i++)
            rects[i].top - rects[i - 1].bottom,
        };
        expect(gaps, hasLength(1));
      });
    });
  }

  testWidgets(
    'wrapped chip rows are spaced alike on every platform, the web included',
    (tester) async {
      await _openDialog(tester, _desktop);

      final chips = find.descendant(
        of: find.widgetWithText(FilterSection, 'Show columns'),
        matching: find.byType(FilterChip),
      );
      final rows = <double, Rect>{};
      for (final element in chips.evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        rows.putIfAbsent(rect.top, () => rect);
      }
      final [first, second, ...] = rows.values.toList();
      // A chip's box includes its tap target, so a full-height target
      // leaves a gap between the visible chips of one row and the next.
      expect(second.top - first.top, kMinInteractiveDimension);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('on a phone, the sections past the fold scroll into reach', (
    tester,
  ) async {
    final viewModel = await _openDialog(tester, _phone);
    final dialog = tester.getRect(find.byType(Dialog));
    expect(
      tester.getRect(find.text('Sort by')).top,
      greaterThan(dialog.bottom),
      reason: 'the test should need to scroll',
    );

    await tester.ensureVisible(find.text('Show done'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show done'));
    await tester.pumpAndSettle();
    expect(viewModel.showDone, isTrue);

    await tester.ensureVisible(find.text('Manual'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manual'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(CardSortOption.title.label).last);
    await tester.pumpAndSettle();
    expect(viewModel.sortOption, CardSortOption.title);
  });

  group('Show columns', () {
    Iterable<FilterChip> columnChips(WidgetTester tester) =>
        tester.widgetList<FilterChip>(
          find.descendant(
            of: find.widgetWithText(FilterSection, 'Show columns'),
            matching: find.byType(FilterChip),
          ),
        );

    testWidgets('can be used while the Spaces shown share columns', (
      tester,
    ) async {
      await _openDialog(tester, _desktop);

      expect(columnChips(tester).map((c) => c.isEnabled), everyElement(true));
      expect(find.text('Spaces shown have different columns'), findsNothing);
    });

    testWidgets('is greyed out, saying why, once one Space adds a column', (
      tester,
    ) async {
      await _openDialog(tester, _desktop, extraColumn: 'Blocked');

      expect(columnChips(tester).map((c) => c.isEnabled), everyElement(false));
      expect(find.text('Spaces shown have different columns'), findsOneWidget);
    });
  });
}
