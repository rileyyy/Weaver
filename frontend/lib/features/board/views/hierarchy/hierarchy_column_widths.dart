import 'package:weaver/features/board/views/hierarchy/hierarchy_column.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_layout.dart';

/// Current width of every Hierarchy column. Immutable; resizing returns a
/// new value. Only columns the user has resized hold a width, so a column
/// left alone follows its [HierarchyColumn.defaultWidth] even if that
/// changes in a later version. Remembered on the device through
/// [toJson]/[HierarchyColumnWidths.fromJson].
class HierarchyColumnWidths {
  HierarchyColumnWidths() : _widths = const {};

  HierarchyColumnWidths._(this._widths);

  /// Reads what [toJson] wrote. Stored data may come from another version
  /// or be damaged, so unknown columns and non-numeric widths are dropped
  /// and widths outside the allowed range are clamped into it.
  factory HierarchyColumnWidths.fromJson(Object? json) {
    if (json is! Map) return HierarchyColumnWidths();
    final byKey = {
      for (final column in HierarchyColumn.values) column.storageKey: column,
    };
    final widths = <HierarchyColumn, double>{};
    for (final MapEntry(:key, :value) in json.entries) {
      final column = byKey[key];
      if (column == null || value is! num || !value.isFinite) continue;
      widths[column] = _clamp(value.toDouble());
    }
    return HierarchyColumnWidths._(widths);
  }

  static const double minWidth = 56;
  static const double maxWidth = 640;

  final Map<HierarchyColumn, double> _widths;

  double operator [](HierarchyColumn column) =>
      _widths[column] ?? column.defaultWidth;

  HierarchyColumnWidths resized(HierarchyColumn column, double deltaX) =>
      HierarchyColumnWidths._({
        ..._widths,
        column: _clamp(this[column] + deltaX),
      });

  /// The resized columns only, keyed by [HierarchyColumn.storageKey].
  Map<String, double> toJson() => {
    for (final MapEntry(:key, :value) in _widths.entries) key.storageKey: value,
  };

  /// Width of a full row of [columns]: padding, each column and the resize
  /// handle after it. Beyond this the view scrolls horizontally.
  double rowWidthOf(List<HierarchyColumn> columns) =>
      2 * hierarchyRowHorizontalPadding +
      columns.fold(
        0.0,
        (sum, column) => sum + this[column] + hierarchyResizeHandleWidth,
      );

  static double _clamp(double width) => width.clamp(minWidth, maxWidth);
}
