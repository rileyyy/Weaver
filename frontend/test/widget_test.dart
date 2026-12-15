import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/app.dart';
import 'package:weaver/core/di/injection.dart';
import 'package:weaver/core/network/server_origin_store.dart';
import 'package:weaver/core/theme/app_theme.dart';
import 'package:weaver/core/theme/appearance.dart';
import 'package:weaver/core/theme/appearance_store.dart';
import 'package:weaver/core/theme/colour_scheme_choice.dart';
import 'package:weaver/features/auth/data/auth_repository.dart';
import 'package:weaver/features/auth/data/auth_session_store.dart';
import 'package:weaver/features/auth/data/secure_token_store.dart';
import 'package:weaver/features/auth/models/auth_session.dart';
import 'package:weaver/features/board/data/board_repository.dart';
import 'package:weaver/features/board/data/calendar_repository.dart';
import 'package:weaver/features/board/data/last_shown_store.dart';
import 'package:weaver/features/board/data/view_repository.dart';
import 'package:weaver/features/board/models/board_data.dart';
import 'package:weaver/features/board/models/last_shown.dart';
import 'package:weaver/features/board/models/saved_view.dart';
import 'package:weaver/features/board/models/swimlane_items.dart';
import 'package:weaver/features/board/models/view_definition.dart';
import 'package:weaver/features/board/models/view_layout.dart';
import 'package:weaver/features/board/views/board_tab.dart';
import 'package:weaver/features/board/views/header/header_bar.dart';
import 'package:weaver/features/board/widgets/board_card.dart';
import 'package:weaver/features/board/widgets/space_section_header.dart';
import 'package:weaver/shared/models/custom_field.dart';
import 'package:weaver/shared/models/space.dart';
import 'package:weaver/shared/models/user.dart';
import 'package:weaver/shared/models/user_kind.dart';
import 'package:weaver/shared/models/work_item.dart';
import 'package:weaver/shared/models/work_item_query.dart';
import 'package:weaver/shared/models/work_item_status.dart';
import 'package:weaver/shared/recurrence/data/recurrence_repository.dart';

import 'core/network/fakes/in_memory_server_origin_store.dart';
import 'core/theme/fakes/in_memory_appearance_store.dart';
import 'features/board/fakes/fake_calendar_repository.dart';
import 'features/board/fakes/fake_view_repository.dart';
import 'features/board/fakes/in_memory_last_shown_store.dart';
import 'shared/fakes/work_items.dart';
import 'shared/recurrence/fake_recurrence_repository.dart';

/// Stands in for the real, network-backed [BoardRepository] so this smoke
/// test never makes an HTTP call. It never writes, so writes aren't stubbed.
class _StubBoardRepository implements BoardRepository {
  _StubBoardRepository({this.spaces = const [Space(id: 'home', name: 'Home')]});

  /// Every Space but Home gets one lane titled "`<Space>` lane" holding one
  /// card titled "`<Space>` card".
  final List<Space> spaces;

  @override
  Future<List<Space>> loadSpaces() => Future.value(spaces);

  @override
  Future<BoardData> loadBoard(String spaceId, String? scopeItemId) =>
      Future.value(
        BoardData(
          statuses: const [WorkItemStatus(id: 'todo', name: 'To Do', order: 0)],
          swimlanes: [
            if (spaceId == 'home')
              SwimlaneItems(
                lane: workItem('epic-board', title: 'Swimlane board'),
                cards: [
                  workItem(
                    'wi-1',
                    title: 'Design swimlane layout',
                    parentId: 'epic-board',
                  ),
                ],
              )
            else
              SwimlaneItems(
                lane: workItem(
                  'lane-$spaceId',
                  spaceId: spaceId,
                  title: '${_nameOf(spaceId)} lane',
                ),
                cards: [
                  workItem(
                    'card-$spaceId',
                    spaceId: spaceId,
                    title: '${_nameOf(spaceId)} card',
                    parentId: 'lane-$spaceId',
                  ),
                ],
              ),
          ],
        ),
      );

  String _nameOf(String spaceId) =>
      spaces.firstWhere((space) => space.id == spaceId).name;

  @override
  Future<List<WorkItem>> loadAllItems(String spaceId) => Future.value(const []);

  @override
  Future<List<CustomField>> loadCustomFields(String spaceId) =>
      Future.value(const []);

  final List<WorkItemQuery> queries = [];

  /// The board's default query hides old Done items; none of these are.
  @override
  Future<List<WorkItem>> queryItems(WorkItemQuery query) async {
    queries.add(query);
    final spaceIds = query.spaceIds.isEmpty
        ? spaces.map((space) => space.id)
        : query.spaceIds;
    return [
      for (final spaceId in spaceIds)
        for (final lane in (await loadBoard(spaceId, null)).swimlanes) ...[
          lane.lane,
          ...lane.cards,
        ],
    ];
  }

  @override
  Future<List<User>> loadUsers() => Future.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

/// Never actually called: the test pre-populates a non-expired session
/// before pumping the app, so [AuthSessionStore.ensureValidSession] returns
/// without needing to refresh.
class _UnusedAuthRepository implements AuthRepository {
  @override
  Future<AuthSession> login(String username, String password) =>
      throw UnimplementedError();

  @override
  Future<AuthSession> refresh(String refreshToken) =>
      throw UnimplementedError();

  @override
  Future<void> logout(String refreshToken) => throw UnimplementedError();
}

/// In-memory stand-in for the real, platform-channel-backed
/// [SecureTokenStore] (flutter_secure_storage has no test-environment
/// implementation).
class _InMemoryTokenStore implements SecureTokenStore {
  String? _token;

  @override
  Future<String?> readRefreshToken() async => _token;

  @override
  Future<void> writeRefreshToken(String token) async => _token = token;

  @override
  Future<void> clear() async => _token = null;
}

const _hierarchyView = SavedView(
  id: 'tree',
  definition: ViewDefinition(
    name: 'Tree of things',
    layout: ViewLayout.hierarchy,
  ),
);

const _overview = SavedView(
  id: overviewId,
  builtIn: true,
  definition: ViewDefinition(name: 'Overview'),
);

Future<void> _openByDefault(SavedView view) async {
  await getIt.unregister<ViewRepository>();
  getIt.registerLazySingleton<ViewRepository>(
    () => FakeViewRepository(defaultView: view, views: [view, _hierarchyView]),
  );
}

/// The app opened again on the same device: the stores and the session
/// outlive it, as they would on disk.
Future<void> _relaunch(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(const WeaverApp());
  await tester.pumpAndSettle();
}

Future<void> _showSeveralSpaces() async {
  await getIt.unregister<BoardRepository>();
  getIt.registerLazySingleton<BoardRepository>(
    () => _StubBoardRepository(
      spaces: const [
        Space(id: 'home', name: 'Home'),
        Space(id: 'admin', name: 'Administration'),
      ],
    ),
  );
}

/// Read from the tabs' content: a collapsed header has no tab bar.
int _shownTab(WidgetTester tester) =>
    tester.widget<TabBarView>(find.byType(TabBarView)).controller!.index;

void main() {
  setUp(() async {
    await getIt.reset();
    configureDependencies();
    getIt
      ..unregister<BoardRepository>()
      ..registerLazySingleton<BoardRepository>(_StubBoardRepository.new)
      ..unregister<ViewRepository>()
      ..registerLazySingleton<ViewRepository>(
        () => FakeViewRepository(views: [allSpacesView, _hierarchyView]),
      )
      ..unregister<AuthRepository>()
      ..registerLazySingleton<AuthRepository>(_UnusedAuthRepository.new)
      ..unregister<SecureTokenStore>()
      ..registerLazySingleton<SecureTokenStore>(_InMemoryTokenStore.new)
      ..unregister<ServerOriginStore>()
      ..registerLazySingleton<ServerOriginStore>(
        () => InMemoryServerOriginStore('https://weaver.test'),
      )
      ..unregister<AppearanceStore>()
      ..registerLazySingleton<AppearanceStore>(InMemoryAppearanceStore.new)
      ..unregister<LastShownStore>()
      ..registerLazySingleton<LastShownStore>(InMemoryLastShownStore.new)
      ..unregister<CalendarRepository>()
      ..registerLazySingleton<CalendarRepository>(FakeCalendarRepository.new)
      ..unregister<RecurrenceRepository>()
      ..registerLazySingleton<RecurrenceRepository>(
        FakeRecurrenceRepository.new,
      );

    await getIt<AuthSessionStore>().setSession(
      AuthSession(
        accessToken: 'test-access-token',
        accessTokenExpiresAtUtc: DateTime.now().toUtc().add(
          const Duration(hours: 1),
        ),
        refreshToken: 'test-refresh-token',
        user: const User(
          id: 'user-1',
          username: 'tester',
          kind: UserKind.human,
        ),
      ),
    );
  });

  testWidgets('renders the board with its swimlanes and columns', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();

    expect(find.text('Weaver'), findsOneWidget);
    // The matching filter chip lives inside the Filters dialog now, not on
    // the main screen, so only the status column header renders by default.
    expect(find.text('To Do'), findsOneWidget);
    expect(find.text('Swimlane board'), findsOneWidget);
    expect(find.text('Design swimlane layout'), findsOneWidget);
  });

  testWidgets('the Filters dialog turns Show done on and back off', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();
    final repository = getIt<BoardRepository>() as _StubBoardRepository;
    expect(repository.queries.last.applyDoneHiding, isTrue);

    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();
    expect(
      find.text('Hiding items completed more than 14 days ago.'),
      findsOneWidget,
    );
    final asked = repository.queries.length;

    await tester.tap(find.text('Show done'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Hiding items'), findsNothing);
    expect(repository.queries, hasLength(asked));

    await tester.tap(find.text('Show done'));
    await tester.pumpAndSettle();
    expect(repository.queries.last.applyDoneHiding, isTrue);
    expect(repository.queries, hasLength(asked + 1));
  });

  testWidgets('switching View opens it in its layout', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();
    expect(find.text('Everything'), findsWidgets);

    await tester.tap(find.byTooltip('Views'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tree of things'));
    await tester.pumpAndSettle();

    final tabs = tester.widget<TabBar>(find.byType(TabBar));
    expect(tabs.controller!.index, BoardTab.hierarchy.index);
    expect(find.text('Tree of things'), findsWidgets);
  });

  testWidgets('the tab bar has no Backlog tab while it is hidden', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();

    expect(find.widgetWithText(Tab, 'Hierarchy'), findsOneWidget);
    expect(find.widgetWithText(Tab, 'Backlog'), findsNothing);
  });

  testWidgets('saving the header as a new View stores it and opens it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'design');
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Views'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save as new View…'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Name'), 'Designs');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    final views = getIt<ViewRepository>() as FakeViewRepository;
    final saved = views.views.last.definition;
    expect(saved.name, 'Designs');
    expect(saved.text, 'design');
    expect(saved.layout, ViewLayout.board);
    expect(find.text('Designs'), findsWidgets);
  });

  testWidgets('the first open on a phone shows Overview in Swim Lanes', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _openByDefault(_overview);

    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();

    expect(_shownTab(tester), BoardTab.swimLanes.index);
  });

  testWidgets('the first open shows Swim Lanes whatever the default View '
      'layout', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _openByDefault(_hierarchyView);

    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();

    expect(find.text('Tree of things'), findsWidgets);
    expect(_shownTab(tester), BoardTab.swimLanes.index);
  });

  testWidgets('the app reopens on the View and tab last shown', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Views'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tree of things'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, 'Agenda'));
    await tester.pumpAndSettle();

    await _relaunch(tester);

    expect(find.text('Tree of things'), findsWidgets);
    expect(_shownTab(tester), BoardTab.agenda.index);
  });

  testWidgets('a remembered View that is gone opens the default View', (
    WidgetTester tester,
  ) async {
    (getIt<LastShownStore>() as InMemoryLastShownStore).byUser['user-1'] =
        const LastShown(viewId: 'deleted', tab: BoardTab.hierarchy);

    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();

    expect(find.text('Everything'), findsWidgets);
    expect(find.text('Tree of things'), findsNothing);
    expect(_shownTab(tester), BoardTab.hierarchy.index);
  });

  testWidgets("another user on the device doesn't open where one left off", (
    WidgetTester tester,
  ) async {
    (getIt<LastShownStore>() as InMemoryLastShownStore).byUser['someone'] =
        const LastShown(viewId: 'tree', tab: BoardTab.agenda);

    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();

    expect(find.text('Everything'), findsWidgets);
    expect(_shownTab(tester), BoardTab.swimLanes.index);
  });

  testWidgets("the header keeps clear of a phone's status bar", (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 120, bottom: 34);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();

    final header = tester.getRect(find.byType(HeaderBar));
    expect(header.top, 0, reason: "the header's color runs behind the bar");
    // A phone starts with the header collapsed to its single row.
    expect(
      tester.getRect(find.byTooltip('Expand header')).top,
      greaterThanOrEqualTo(120),
    );
    final body = tester.getRect(find.byType(TabBarView));
    expect(body.bottom, lessThanOrEqualTo(844 - 34));
  });

  testWidgets('the date range lives in the Filters dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();
    expect(find.text('Show items active'), findsNothing);

    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();

    expect(find.text('Show items active'), findsOneWidget);
  });

  for (final (label, size, compact) in [
    ('a landscape phone', const Size(844, 390), true),
    ('a desktop', const Size(1280, 800), false),
  ]) {
    testWidgets('swim-lane cards are ${compact ? '' : 'not '}compact on '
        '$label', (WidgetTester tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const WeaverApp());
      await tester.pumpAndSettle();

      expect(_shownTab(tester), BoardTab.swimLanes.index);
      final card = tester.widget<BoardCard>(find.byType(BoardCard).first);
      expect(card.compact, compact);
    });
  }

  group('while several Spaces show on the swim-lane board', () {
    setUp(_showSeveralSpaces);

    Future<void> pumpBoard(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const WeaverApp());
      await tester.pumpAndSettle();
      expect(_shownTab(tester), BoardTab.swimLanes.index);
    }

    testWidgets("a Space's chevron hides its status header and lanes, and "
        'only its own', (WidgetTester tester) async {
      await pumpBoard(tester);
      expect(find.text('To Do'), findsNWidgets(2));

      await tester.tap(find.byTooltip('Collapse Administration'));
      await tester.pumpAndSettle();

      expect(find.text('Administration lane'), findsNothing);
      expect(find.text('Administration card'), findsNothing);
      expect(find.text('To Do'), findsOneWidget);
      expect(find.text('Swimlane board'), findsOneWidget);
      expect(find.text('Design swimlane layout'), findsOneWidget);
      expect(find.byTooltip('Expand Administration'), findsOneWidget);
      expect(find.byTooltip('Collapse Home'), findsOneWidget);
      expect(find.text('Administration'), findsWidgets, reason: 'heading');
    });

    testWidgets('expanding a Space brings back its lanes as they were', (
      WidgetTester tester,
    ) async {
      await pumpBoard(tester);
      await tester.tap(find.byTooltip('Collapse').first);
      await tester.pumpAndSettle();
      final collapsedLanes = find.byTooltip('Expand').evaluate().length;
      expect(collapsedLanes, 1);

      await tester.tap(find.byTooltip('Collapse Home'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Expand'), findsNothing);
      await tester.tap(find.byTooltip('Expand Home'));
      await tester.pumpAndSettle();

      expect(find.text('Swimlane board'), findsOneWidget);
      expect(find.byTooltip('Expand'), findsNWidgets(collapsedLanes));
      expect(find.text('To Do'), findsNWidgets(2));
    });

    testWidgets("tapping a Space's name still shows only that Space", (
      WidgetTester tester,
    ) async {
      await pumpBoard(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(SpaceSectionHeader),
          matching: find.text('Administration'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SpaceSectionHeader), findsNothing);
      expect(find.text('Swimlane board'), findsNothing);
      expect(find.text('Administration lane'), findsOneWidget);
    });

    testWidgets("a Space's chevron doesn't also show only that Space", (
      WidgetTester tester,
    ) async {
      await pumpBoard(tester);

      await tester.tap(find.byTooltip('Collapse Administration'));
      await tester.pumpAndSettle();

      expect(find.byType(SpaceSectionHeader), findsNWidgets(2));
      expect(find.text('Swimlane board'), findsOneWidget);
    });
  });

  testWidgets('the Appearance button restyles the app and remembers it', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Appearance'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forest'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    expect(
      app.darkTheme!.colorScheme,
      AppTheme.dark(ColourSchemeChoice.forest).colorScheme,
    );
    final store = getIt<AppearanceStore>() as InMemoryAppearanceStore;
    expect(store.stored.scheme, ColourSchemeChoice.forest);
    expect(store.stored.mode, ThemeMode.dark);
  });

  testWidgets('the app opens in the remembered appearance', (
    WidgetTester tester,
  ) async {
    (getIt<AppearanceStore>() as InMemoryAppearanceStore).stored =
        const Appearance(
          scheme: ColourSchemeChoice.rose,
          mode: ThemeMode.light,
        );

    await tester.pumpWidget(const WeaverApp());
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.light);
    expect(
      app.theme!.colorScheme,
      AppTheme.light(ColourSchemeChoice.rose).colorScheme,
    );
  });
}
