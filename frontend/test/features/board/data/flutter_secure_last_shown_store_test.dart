import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/data/flutter_secure_last_shown_store.dart';
import 'package:weaver/features/board/models/last_shown.dart';
import 'package:weaver/features/board/views/board_tab.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test('reads back what was written, per user', () async {
    final store = FlutterSecureLastShownStore();

    await store.write(
      'ann',
      const LastShown(viewId: 'tree', tab: BoardTab.hierarchy),
    );

    expect(
      await store.read('ann'),
      const LastShown(viewId: 'tree', tab: BoardTab.hierarchy),
    );
    expect(await store.read('bob'), isNull);
  });

  test('a View without a tab reads back without one', () async {
    final store = FlutterSecureLastShownStore();
    await store.write(
      'ann',
      const LastShown(viewId: 'tree', tab: BoardTab.agenda),
    );

    await store.write('ann', const LastShown(viewId: 'tree'));

    expect(await store.read('ann'), const LastShown(viewId: 'tree'));
  });

  test('a tab this version does not know reads as no tab', () async {
    FlutterSecureStorage.setMockInitialValues({
      'last_shown_view.ann': 'tree',
      'last_shown_tab.ann': 'backlog',
    });

    expect(
      await FlutterSecureLastShownStore().read('ann'),
      const LastShown(viewId: 'tree'),
    );
  });
}
