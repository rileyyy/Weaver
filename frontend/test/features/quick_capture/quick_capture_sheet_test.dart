import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/core/network/network_exception.dart';
import 'package:weaver/features/quick_capture/models/capture_draft.dart';
import 'package:weaver/features/quick_capture/models/shared_file.dart';
import 'package:weaver/features/quick_capture/quick_capture_sheet.dart';
import 'package:weaver/features/quick_capture/quick_capture_view_model.dart';
import 'package:weaver/shared/models/work_item.dart';

import 'fakes/fake_quick_capture_repository.dart';
import 'fakes/quick_capture_fakes.dart';

void main() {
  late FakeQuickCaptureRepository repository;
  late QuickCaptureViewModel viewModel;
  WorkItem? result;
  var closed = false;

  setUp(() {
    repository = FakeQuickCaptureRepository();
    viewModel = QuickCaptureViewModel(
      FakeSpaceRepository(),
      FakeStatusRepository(),
      repository,
      InMemoryCaptureSpaceStore(),
      const FakeCurrentUser('alice'),
    );
    result = null;
    closed = false;
  });

  tearDown(() => viewModel.dispose());

  Future<void> open(WidgetTester tester, CaptureDraft draft) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showQuickCaptureSheet(
                  context,
                  viewModel: viewModel,
                  draft: draft,
                );
                closed = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  testWidgets('is prefilled from the shared draft', (tester) async {
    await open(
      tester,
      const CaptureDraft(
        title: 'Best tomato soup',
        description: 'Grandma says add basil',
        url: 'https://example.com/soup',
        files: [
          SharedFile(
            fileName: 'pic.jpg',
            bytes: [1],
            contentType: 'image/jpeg',
          ),
        ],
      ),
    );

    expect(find.text('Add to Weaver'), findsOneWidget);
    expect(find.text('Best tomato soup'), findsOneWidget);
    expect(find.text('Grandma says add basil'), findsOneWidget);
    expect(find.text('https://example.com/soup'), findsOneWidget);
    expect(find.text('pic.jpg'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
  });

  testWidgets('saves with When and the link, then closes with the item', (
    tester,
  ) async {
    await open(
      tester,
      const CaptureDraft(title: 'Soup', url: 'https://example.com/soup'),
    );

    await tester.enterText(field('When (optional)'), 'this weekend');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.calls, [
      'create home home-todo Soup -',
      'when new v1 this weekend',
      'link new https://example.com/soup',
    ]);
    expect(closed, isTrue);
    expect(result?.number, 42);
  });

  testWidgets('a removed link is not saved', (tester) async {
    await open(
      tester,
      const CaptureDraft(title: 'Soup', url: 'https://example.com/soup'),
    );

    await tester.tap(find.byTooltip('Remove link'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['create home home-todo Soup -']);
  });

  testWidgets('Save is off until there is a title', (tester) async {
    await open(tester, const CaptureDraft());

    FilledButton save() =>
        tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'));
    expect(save().onPressed, isNull);

    await tester.enterText(field('Title'), 'Call the plumber');
    await tester.pump();

    expect(save().onPressed, isNotNull);
  });

  testWidgets('offline: stays open with the text and an error', (tester) async {
    repository
      ..failOn = 'create'
      ..error = const NetworkException();
    await open(tester, const CaptureDraft(title: 'Soup'));

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(closed, isFalse);
    expect(find.text(QuickCaptureViewModel.offlineError), findsOneWidget);
    expect(find.text('Soup'), findsOneWidget);
  });

  testWidgets('saves to the Space picked in the menu', (tester) async {
    await open(tester, const CaptureDraft(title: 'Ship it'));

    await tester.tap(find.byType(DropdownMenu<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Software').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.calls.single, startsWith('create software sw-backlog'));
  });
}
