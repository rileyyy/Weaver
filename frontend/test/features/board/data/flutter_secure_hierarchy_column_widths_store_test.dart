import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/data/flutter_secure_hierarchy_column_widths_store.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('reads back what was written', () async {
    final store = FlutterSecureHierarchyColumnWidthsStore();

    await store.write(
      HierarchyColumnWidths().resized(HierarchyColumn.title, 60),
    );

    final read = await store.read();
    expect(
      read[HierarchyColumn.title],
      HierarchyColumn.title.defaultWidth + 60,
    );
    expect(read[HierarchyColumn.status], HierarchyColumn.status.defaultWidth);
  });

  test('nothing stored reads as the default widths', () async {
    final read = await FlutterSecureHierarchyColumnWidthsStore().read();

    expect(read.toJson(), isEmpty);
  });

  test('damaged JSON reads as the default widths', () async {
    FlutterSecureStorage.setMockInitialValues({
      'hierarchy_column_widths': '{"title": 300',
    });

    final read = await FlutterSecureHierarchyColumnWidthsStore().read();

    expect(read.toJson(), isEmpty);
  });
}
