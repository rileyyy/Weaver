import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/quick_capture/models/capture_origin.dart';
import 'package:weaver/features/quick_capture/models/shared_payload.dart';
import 'package:weaver/features/quick_capture/quick_capture_host.dart';
import 'package:weaver/features/quick_capture/quick_capture_view_model.dart';

import 'fakes/fake_capture_inbox.dart';
import 'fakes/fake_quick_capture_repository.dart';
import 'fakes/quick_capture_fakes.dart';

void main() {
  late FakeCaptureInbox inbox;
  late FakeQuickCaptureRepository repository;
  late List<String> opened;

  setUp(() {
    inbox = FakeCaptureInbox();
    repository = FakeQuickCaptureRepository();
    opened = [];
  });

  tearDown(() => inbox.close());

  QuickCaptureViewModel createViewModel() => QuickCaptureViewModel(
    FakeSpaceRepository(),
    FakeStatusRepository(),
    repository,
    InMemoryCaptureSpaceStore(),
    const FakeCurrentUser('alice'),
  );

  Future<void> pumpHost(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuickCaptureHost(
          inbox: inbox,
          createViewModel: createViewModel,
          openWorkItemDetails:
              (context, {required workItemId, onDrillInto}) async {
                opened.add(workItemId);
                return false;
              },
          child: const Scaffold(body: Text('board')),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a share that launched the app opens the sheet prefilled', (
    tester,
  ) async {
    inbox.pending = const SharedPayload(
      origin: CaptureOrigin.share,
      subject: 'Best soup',
      text: 'https://example.com/soup',
    );

    await pumpHost(tester);

    expect(find.text('Add to Weaver'), findsOneWidget);
    expect(find.text('Best soup'), findsOneWidget);
    expect(find.text('https://example.com/soup'), findsOneWidget);
  });

  testWidgets('saving a share hands back to the sharing app', (tester) async {
    inbox.pending = const SharedPayload(
      origin: CaptureOrigin.share,
      text: 'Call the plumber',
    );
    await pumpHost(tester);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(inbox.finishedShares, ['Added #42 to Weaver']);
    expect(find.text('Add to Weaver'), findsNothing);
  });

  testWidgets('the widget opens an empty sheet; saving offers to open it', (
    tester,
  ) async {
    await pumpHost(tester);
    expect(find.text('Add to Weaver'), findsNothing);

    inbox.deliver(const SharedPayload(origin: CaptureOrigin.widget));
    await tester.pumpAndSettle();
    expect(find.text('Add to Weaver'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Water plants',
    );
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(repository.calls, ['create home home-todo Water plants -']);
    expect(inbox.finishedShares, isEmpty);
    expect(find.text('Added #42 to Weaver'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(opened, ['new']);
  });

  testWidgets('a cancelled capture saves nothing', (tester) async {
    inbox.pending = const SharedPayload(
      origin: CaptureOrigin.share,
      text: 'Maybe later',
    );
    await pumpHost(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(repository.calls, isEmpty);
    expect(inbox.finishedShares, isEmpty);
    expect(find.text('board'), findsOneWidget);
  });
}
