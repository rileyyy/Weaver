import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths_view_model.dart';

import '../../fakes/in_memory_hierarchy_column_widths_store.dart';

void main() {
  test('starts at the defaults until the stored widths load', () async {
    final store = InMemoryHierarchyColumnWidthsStore(
      HierarchyColumnWidths().resized(HierarchyColumn.tags, 50),
    );
    final viewModel = HierarchyColumnWidthsViewModel(store);
    expect(viewModel.widths[HierarchyColumn.tags], 200);

    var notified = 0;
    viewModel.addListener(() => notified++);
    await viewModel.load();

    expect(viewModel.widths[HierarchyColumn.tags], 250);
    expect(notified, 1);
  });

  test('storage is read once however often the view asks', () async {
    final store = InMemoryHierarchyColumnWidthsStore();
    final viewModel = HierarchyColumnWidthsViewModel(store);

    await Future.wait([viewModel.load(), viewModel.load()]);
    await viewModel.load();

    expect(store.reads, 1);
  });

  test('a drag applies at once but is stored only when it ends', () async {
    final store = InMemoryHierarchyColumnWidthsStore();
    final viewModel = HierarchyColumnWidthsViewModel(store)
      ..resize(HierarchyColumn.title, 10)
      ..resize(HierarchyColumn.title, 15);

    expect(viewModel.widths[HierarchyColumn.title], 305);
    await pumpEventQueue();
    expect(store.writes, 0);

    viewModel.saveResize();
    await pumpEventQueue();

    expect(store.writes, 1);
    expect(store.stored[HierarchyColumn.title], 305);
  });

  test('a drag made before the stored widths load is kept', () async {
    final store = InMemoryHierarchyColumnWidthsStore(
      HierarchyColumnWidths().resized(HierarchyColumn.status, 100),
    );
    final viewModel = HierarchyColumnWidthsViewModel(store);

    final loading = viewModel.load();
    viewModel.resize(HierarchyColumn.title, 20);
    await loading;

    expect(viewModel.widths[HierarchyColumn.title], 300);
    expect(viewModel.widths[HierarchyColumn.status], 140);
  });
}
