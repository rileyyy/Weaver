import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/features/board/board_view_model.dart';
import 'package:weaver/features/board/data/board_repository.dart';
import 'package:weaver/features/board/models/board_data.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_column_widths_view_model.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_layout.dart';
import 'package:weaver/features/board/views/hierarchy/hierarchy_view.dart';
import 'package:weaver/features/board/views/hierarchy/widgets/header_cell.dart';
import 'package:weaver/features/board/views/hierarchy/widgets/resize_handle.dart';
import 'package:weaver/shared/data/work_item_store.dart';
import 'package:weaver/shared/models/custom_field.dart';
import 'package:weaver/shared/models/custom_field_kind.dart';
import 'package:weaver/shared/models/space.dart';
import 'package:weaver/shared/models/user.dart';
import 'package:weaver/shared/models/work_item.dart';
import 'package:weaver/shared/models/work_item_query.dart';
import 'package:weaver/shared/models/work_item_status.dart';
import 'package:weaver/shared/models/work_item_type.dart';

import '../../../../features/board/fakes/fake_view_repository.dart';
import '../../../../features/board/fakes/in_memory_hierarchy_column_widths_store.dart';
import '../../../../shared/fakes/work_items.dart';

const _projectColor = Color(0xFFD81B60);

class _HierarchyOnlyRepository implements BoardRepository {
  _HierarchyOnlyRepository({
    this.customFields = const [],
    this.spaces = const [Space(id: 'home', name: 'Home')],
  });

  final List<Space> spaces;

  /// The Space's fields; when there are any, the root and child hold a
  /// budget.
  final List<CustomField> customFields;

  @override
  Future<List<CustomField>> loadCustomFields(String spaceId) async =>
      customFields;

  Map<String, Object?> _budget(num amount) =>
      customFields.isEmpty ? const {} : {'field-budget': amount};

  @override
  Future<List<Space>> loadSpaces() async => spaces;

  @override
  Future<BoardData> loadBoard(String spaceId, String? scopeItemId) async =>
      const BoardData(
        statuses: [WorkItemStatus(id: 'todo', name: 'To Do', order: 0)],
        swimlanes: [],
        types: [
          WorkItemType(
            id: 'project',
            name: 'Project',
            order: 0,
            color: _projectColor,
          ),
        ],
      );

  @override
  Future<List<WorkItem>> loadAllItems(String spaceId) async => [
    if (spaceId != 'home')
      workItem('$spaceId-item', spaceId: spaceId, title: 'In $spaceId')
    else ...[
      workItem(
        'root',
        number: 1,
        parentId: null,
        title: 'A root item with a fairly long title',
        statusId: 'todo',
        typeId: 'project',
        tags: ['urgent', 'design'],
        fields: _budget(1000),
      ),
      workItem(
        'child',
        number: 2,
        parentId: 'root',
        title: 'Child',
        statusId: 'todo',
        fields: _budget(250),
      ),
    ],
  ];

  /// The board's default query hides old Done items; none of these are.
  @override
  Future<List<WorkItem>> queryItems(WorkItemQuery query) => Future.wait(
    query.spaceIds.map(loadAllItems),
  ).then((lists) => [for (final list in lists) ...list]);

  @override
  Future<List<User>> loadUsers() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

HierarchyColumnWidthsViewModel _columnWidths([
  InMemoryHierarchyColumnWidthsStore? store,
]) => HierarchyColumnWidthsViewModel(
  store ?? InMemoryHierarchyColumnWidthsStore(),
);

double _headerWidth(WidgetTester tester, String label) =>
    tester.widget<HeaderCell>(find.widgetWithText(HeaderCell, label)).width;

Future<void> _pumpHierarchy(
  WidgetTester tester,
  _HierarchyOnlyRepository repository, {
  void Function(Space space)? onSpaceTapped,
  HierarchyColumnWidthsViewModel? columnWidths,
}) async {
  tester.view.physicalSize = const Size(1600, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final viewModel = BoardViewModel(
    repository,
    WorkItemStore(),
    FakeViewRepository(),
  );
  await viewModel.load();
  await viewModel.loadHierarchy();
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: HierarchyView(
          viewModel: viewModel,
          columnWidths: columnWidths ?? _columnWidths(),
          onItemOpened: (_) {},
          onAssignRequested: (_, _) {},
          onAddTagsRequested: (_, _) {},
          onSpaceTapped: onSpaceTapped ?? (_) {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets("while several Spaces show, each Space's trees sit under its "
      'heading, which opens that Space', (tester) async {
    final tapped = <String>[];
    await _pumpHierarchy(
      tester,
      _HierarchyOnlyRepository(
        spaces: const [
          Space(id: 'home', name: 'Home'),
          Space(id: 'village', name: 'Village'),
        ],
      ),
      onSpaceTapped: (space) => tapped.add(space.id),
    );

    final home = tester.getTopLeft(find.text('Home')).dy;
    final root = tester.getTopLeft(find.textContaining('A root item')).dy;
    final village = tester.getTopLeft(find.text('Village')).dy;
    final villageItem = tester.getTopLeft(find.text('In village')).dy;
    expect(home < root && root < village && village < villageItem, isTrue);
    expect(
      find.byTooltip('Collapse Home'),
      findsNothing,
      reason: 'only the swim-lane board collapses a Space',
    );

    await tester.tap(find.text('Village'));
    expect(tapped, ['village']);
  });

  testWidgets("a Totals column shows each item's own value and its "
      "sub-items' total apart", (tester) async {
    await _pumpHierarchy(
      tester,
      _HierarchyOnlyRepository(
        customFields: const [
          CustomField(
            id: 'field-budget',
            typeId: 'project',
            name: 'Budget',
            kind: CustomFieldKind.currency,
            order: 0,
            rollsUp: true,
          ),
        ],
      ),
    );

    expect(find.text('Totals'), findsOneWidget);
    expect(find.text('Budget 1000.00 · sub-items 250.00'), findsOneWidget);
    expect(find.text('Budget 250.00'), findsOneWidget);
  });

  testWidgets('without a roll-up field there is no Totals column', (
    tester,
  ) async {
    await _pumpHierarchy(tester, _HierarchyOnlyRepository());

    expect(find.text('Totals'), findsNothing);
  });

  testWidgets("a title is underlined in its type's colour", (tester) async {
    final viewModel = BoardViewModel(
      _HierarchyOnlyRepository(),
      WorkItemStore(),
      FakeViewRepository(),
    );
    await viewModel.load();
    await viewModel.loadHierarchy();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HierarchyView(
            viewModel: viewModel,
            columnWidths: _columnWidths(),
            onItemOpened: (_) {},
            onAssignRequested: (_, _) {},
            onAddTagsRequested: (_, _) {},
            onSpaceTapped: (_) {},
          ),
        ),
      ),
    );

    final root = tester.widget<Text>(
      find.text('A root item with a fairly long title'),
    );
    final child = tester.widget<Text>(find.text('Child'));
    expect(root.style?.decoration, TextDecoration.underline);
    expect(root.style?.decorationColor, _projectColor);
    expect(child.style?.decoration, isNull);
  });

  testWidgets('a narrow screen scrolls horizontally instead of overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final viewModel = BoardViewModel(
      _HierarchyOnlyRepository(),
      WorkItemStore(),
      FakeViewRepository(),
    );
    await viewModel.load();
    await viewModel.loadHierarchy();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HierarchyView(
            viewModel: viewModel,
            columnWidths: _columnWidths(),
            onItemOpened: (_) {},
            onAssignRequested: (_, _) {},
            onAddTagsRequested: (_, _) {},
            onSpaceTapped: (_) {},
          ),
        ),
      ),
    );

    // A RenderFlex overflow would be reported as a test failure here.
    expect(find.text('Child'), findsOneWidget);
    final scrollable = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(scrollable.scrollDirection, Axis.horizontal);

    await tester.drag(find.text('Child'), const Offset(-300, 0));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'the caret indents with the title while other columns stay aligned',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final viewModel = BoardViewModel(
        _HierarchyOnlyRepository(),
        WorkItemStore(),
        FakeViewRepository(),
      );
      await viewModel.load();
      await viewModel.loadHierarchy();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HierarchyView(
              viewModel: viewModel,
              columnWidths: _columnWidths(),
              onItemOpened: (_) {},
              onAssignRequested: (_, _) {},
              onAddTagsRequested: (_, _) {},
              onSpaceTapped: (_) {},
            ),
          ),
        ),
      );

      // Only the root has children, so it has the only caret; the child's
      // title must start one indent level further right than the root's.
      final caretX = tester.getTopLeft(find.byIcon(Icons.expand_more)).dx;
      final rootTitleX = tester
          .getTopLeft(find.text('A root item with a fairly long title'))
          .dx;
      final childTitleX = tester.getTopLeft(find.text('Child')).dx;
      final statusXs = tester
          .widgetList(find.text('To Do'))
          .map((w) => tester.getTopLeft(find.byWidget(w)).dx)
          .toList();
      final titleHeaderX = tester.getTopLeft(find.text('Title')).dx;

      expect(caretX, lessThan(rootTitleX));
      expect(caretX, greaterThanOrEqualTo(titleHeaderX));
      expect(childTitleX - rootTitleX, hierarchyIndentPerLevel);
      expect(statusXs, hasLength(2));
      expect(statusXs.first, statusXs.last);
    },
  );

  testWidgets('column widths stored on the device are used', (tester) async {
    final store = InMemoryHierarchyColumnWidthsStore(
      HierarchyColumnWidths().resized(HierarchyColumn.title, 100),
    );

    await _pumpHierarchy(
      tester,
      _HierarchyOnlyRepository(),
      columnWidths: _columnWidths(store),
    );
    await tester.pump();

    expect(_headerWidth(tester, 'Title'), 380);
    expect(_headerWidth(tester, 'Status'), HierarchyColumn.status.defaultWidth);
  });

  testWidgets('a resize is stored once, when the drag ends', (tester) async {
    final store = InMemoryHierarchyColumnWidthsStore();
    await _pumpHierarchy(
      tester,
      _HierarchyOnlyRepository(),
      columnWidths: _columnWidths(store),
    );

    // The second handle sits after the Title column.
    final handle = find.byType(ResizeHandle).at(1);
    final gesture = await tester.startGesture(
      tester.getCenter(handle),
      kind: PointerDeviceKind.mouse,
    );
    for (var i = 0; i < 5; i++) {
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
    }
    expect(store.writes, 0, reason: 'nothing is stored mid-drag');

    await gesture.up();
    await tester.pump();

    final width = _headerWidth(tester, 'Title');
    expect(width, greaterThan(HierarchyColumn.title.defaultWidth));
    expect(store.writes, 1);
    expect(store.stored[HierarchyColumn.title], width);
  });
}
