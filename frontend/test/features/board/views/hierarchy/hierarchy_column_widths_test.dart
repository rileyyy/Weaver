import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_layout.dart';

void main() {
  test('every column starts at its default width', () {
    final widths = HierarchyColumnWidths();

    for (final column in HierarchyColumn.values) {
      expect(widths[column], column.defaultWidth);
    }
  });

  test('resizing returns a new value and leaves other columns alone', () {
    final original = HierarchyColumnWidths();

    final resized = original.resized(HierarchyColumn.title, 40);

    expect(
      resized[HierarchyColumn.title],
      HierarchyColumn.title.defaultWidth + 40,
    );
    expect(
      resized[HierarchyColumn.status],
      HierarchyColumn.status.defaultWidth,
    );
    expect(original[HierarchyColumn.title], HierarchyColumn.title.defaultWidth);
  });

  test('widths are clamped to the allowed range', () {
    final widths = HierarchyColumnWidths()
        .resized(HierarchyColumn.number, -1000)
        .resized(HierarchyColumn.tags, 5000);

    expect(widths[HierarchyColumn.number], HierarchyColumnWidths.minWidth);
    expect(widths[HierarchyColumn.tags], HierarchyColumnWidths.maxWidth);
  });

  test('rowWidthOf grows with the columns', () {
    final widths = HierarchyColumnWidths();
    const columns = HierarchyColumn.values;

    expect(
      widths.resized(HierarchyColumn.title, 100).rowWidthOf(columns),
      widths.rowWidthOf(columns) + 100,
    );
  });

  test('rowWidthOf counts only the columns shown', () {
    final widths = HierarchyColumnWidths();

    expect(
      widths.rowWidthOf(HierarchyColumn.values) -
          widths.rowWidthOf(HierarchyColumn.shown(withTotals: false)),
      widths[HierarchyColumn.totals] + hierarchyResizeHandleWidth,
    );
  });

  group('stored as JSON', () {
    test('only resized columns are stored, by their storage key', () {
      final widths = HierarchyColumnWidths()
          .resized(HierarchyColumn.assignedTo, 40)
          .resized(HierarchyColumn.totals, -60);

      expect(widths.toJson(), {'assignedTo': 200.0, 'totals': 200.0});
    });

    test('reads back what it wrote', () {
      final widths = HierarchyColumnWidths()
          .resized(HierarchyColumn.number, 10)
          .resized(HierarchyColumn.title, 120);

      final read = HierarchyColumnWidths.fromJson(widths.toJson());

      for (final column in HierarchyColumn.values) {
        expect(read[column], widths[column], reason: column.name);
      }
      expect(read.toJson(), widths.toJson());
    });

    test('a column left alone follows its default', () {
      final read = HierarchyColumnWidths.fromJson({'title': 300});

      expect(read[HierarchyColumn.status], HierarchyColumn.status.defaultWidth);
      expect(read.toJson(), {'title': 300.0});
    });

    test('unknown columns and non-numeric widths are dropped', () {
      final read = HierarchyColumnWidths.fromJson({
        'priority': 200,
        'title': 'wide',
        'status': null,
        'tags': 220,
      });

      expect(read.toJson(), {'tags': 220.0});
    });

    test('widths outside the allowed range are clamped', () {
      final read = HierarchyColumnWidths.fromJson({
        'number': 1,
        'title': 99999,
        'status': -50,
      });

      expect(read[HierarchyColumn.number], HierarchyColumnWidths.minWidth);
      expect(read[HierarchyColumn.title], HierarchyColumnWidths.maxWidth);
      expect(read[HierarchyColumn.status], HierarchyColumnWidths.minWidth);
    });

    test('anything but an object reads as the defaults', () {
      for (final json in [
        null,
        42,
        'title',
        <Object?>[300],
      ]) {
        expect(
          HierarchyColumnWidths.fromJson(json).toJson(),
          isEmpty,
          reason: '$json',
        );
      }
    });
  });
}
