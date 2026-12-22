import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths.dart';

/// Keeps the Hierarchy view's [HierarchyColumnWidths] on this device. One
/// set for every Space and View: how wide a column should be depends on the
/// screen more than on what it lists.
abstract class HierarchyColumnWidthsStore {
  Future<HierarchyColumnWidths> read();

  Future<void> write(HierarchyColumnWidths widths);
}
