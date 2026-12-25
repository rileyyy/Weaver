import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/core/network/network_exception.dart';
import 'package:weaver/features/quick_capture/models/shared_file.dart';
import 'package:weaver/features/quick_capture/quick_capture_view_model.dart';

import 'fakes/fake_quick_capture_repository.dart';
import 'fakes/quick_capture_fakes.dart';

void main() {
  late FakeSpaceRepository spaces;
  late FakeQuickCaptureRepository repository;
  late InMemoryCaptureSpaceStore spaceStore;
  late QuickCaptureViewModel viewModel;

  setUp(() {
    spaces = FakeSpaceRepository();
    repository = FakeQuickCaptureRepository();
    spaceStore = InMemoryCaptureSpaceStore();
    viewModel = QuickCaptureViewModel(
      spaces,
      FakeStatusRepository(),
      repository,
      spaceStore,
      const FakeCurrentUser('alice'),
    );
  });

  tearDown(() => viewModel.dispose());

  group('load', () {
    test('defaults to the first Space', () async {
      await viewModel.load();

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.spaces.map((s) => s.name), ['Home', 'Software']);
      expect(viewModel.selectedSpaceId, 'home');
    });

    test('defaults to the Space last saved to', () async {
      spaceStore.saved['alice'] = 'software';

      await viewModel.load();

      expect(viewModel.selectedSpaceId, 'software');
    });

    test('ignores a remembered Space that no longer exists', () async {
      spaceStore.saved['alice'] = 'deleted';

      await viewModel.load();

      expect(viewModel.selectedSpaceId, 'home');
    });

    test('says so when offline', () async {
      spaces.error = const NetworkException();

      await viewModel.load();

      expect(viewModel.loadError, QuickCaptureViewModel.offlineError);
      expect(viewModel.selectedSpaceId, isNull);
    });
  });

  group('save', () {
    setUp(() => viewModel.load());

    test("creates a top-level item in the Space's first status", () async {
      final item = await viewModel.save(title: '  Buy filters ');

      expect(item?.number, 42);
      expect(repository.calls, ['create home home-todo Buy filters -']);
      expect(viewModel.error, isNull);
    });

    test('adds When, the link and each file after creating', () async {
      await viewModel.save(
        title: 'Soup',
        description: 'From the blog',
        when: 'this weekend',
        url: 'https://example.com/soup',
        files: const [
          SharedFile(fileName: 'a.jpg', bytes: [1], contentType: 'image/jpeg'),
        ],
      );

      expect(repository.calls, [
        'create home home-todo Soup From the blog',
        'when new v1 this weekend',
        'link new https://example.com/soup',
        'file new a.jpg',
      ]);
    });

    test('skips a blank When', () async {
      await viewModel.save(title: 'Soup', when: '   ');

      expect(repository.calls, hasLength(1));
    });

    test('remembers the Space for next time', () async {
      viewModel.selectSpace('software');

      await viewModel.save(title: 'Ship it');

      expect(repository.calls.single, startsWith('create software sw-backlog'));
      expect(spaceStore.saved['alice'], 'software');
    });

    test('does nothing without a title', () async {
      final item = await viewModel.save(title: '  ');

      expect(item, isNull);
      expect(repository.calls, isEmpty);
    });

    test('offline: keeps everything and says so', () async {
      repository
        ..failOn = 'create'
        ..error = const NetworkException();

      final item = await viewModel.save(title: 'Soup');

      expect(item, isNull);
      expect(viewModel.error, QuickCaptureViewModel.offlineError);
      expect(viewModel.isCreated, isFalse);
      expect(spaceStore.saved, isEmpty);
    });

    test(
      'a retry after a part-way failure finishes without a duplicate',
      () async {
        repository.failOn = 'link';

        final first = await viewModel.save(
          title: 'Soup',
          when: 'soon',
          url: 'https://example.com',
        );

        expect(first, isNull);
        expect(viewModel.isCreated, isTrue);
        expect(viewModel.error, startsWith('Added #42, but not everything'));

        final second = await viewModel.save(
          title: 'Soup',
          when: 'soon',
          url: 'https://example.com',
        );

        expect(second, isNotNull);
        expect(repository.calls, [
          'create home home-todo Soup -',
          'when new v1 soon',
          'link new https://example.com',
          'link new https://example.com',
        ]);
      },
    );

    test("shows the server's reason for a refusal", () async {
      repository
        ..failOn = 'create'
        ..error = const ApiException(
          'x',
          statusCode: 400,
          detail: 'Title is too long.',
        );

      await viewModel.save(title: 'Soup');

      expect(viewModel.error, 'Title is too long.');
    });

    test('the Space is fixed once the item exists', () async {
      repository.failOn = 'link';
      await viewModel.save(title: 'Soup', url: 'https://example.com');

      viewModel.selectSpace('software');

      expect(viewModel.selectedSpaceId, 'home');
    });
  });
}
