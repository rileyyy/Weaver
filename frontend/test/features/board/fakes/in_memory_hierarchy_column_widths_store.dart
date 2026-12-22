import 'package:weaver/features/board/data/hierarchy_column_widths_store.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths.dart';

/// flutter_secure_storage has no test-environment implementation.
class InMemoryHierarchyColumnWidthsStore implements HierarchyColumnWidthsStore {
  InMemoryHierarchyColumnWidthsStore([HierarchyColumnWidths? stored])
    : stored = stored ?? HierarchyColumnWidths();

  HierarchyColumnWidths stored;
  int reads = 0;
  int writes = 0;

  @override
  Future<HierarchyColumnWidths> read() async {
    reads++;
    return stored;
  }

  @override
  Future<void> write(HierarchyColumnWidths widths) async {
    writes++;
    stored = widths;
  }
}
