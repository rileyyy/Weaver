import 'package:weaver/features/board/data/board_repository.dart';
import 'package:weaver/features/board/models/board_data.dart';
import 'package:weaver/features/board/models/swimlane_items.dart';
import 'package:weaver/shared/models/custom_field.dart';
import 'package:weaver/shared/models/space.dart';
import 'package:weaver/shared/models/user.dart';
import 'package:weaver/shared/models/work_item.dart';
import 'package:weaver/shared/models/work_item_query.dart';
import 'package:weaver/shared/models/work_item_status.dart';

import '../../../shared/fakes/work_items.dart';

/// A read-only board: each Space has the named statuses, in order, and one
/// lane holding one card with [tags]. Status ids are `<space id>-<name>`.
class FakeBoardRepository implements BoardRepository {
  FakeBoardRepository({
    required this.statusNamesBySpace,
    this.spaces = const [Space(id: 'home', name: 'Home')],
    this.tags = const [],
  });

  final List<Space> spaces;
  final Map<String, List<String>> statusNamesBySpace;
  final List<String> tags;

  @override
  Future<List<Space>> loadSpaces() async => spaces;

  @override
  Future<BoardData> loadBoard(String spaceId, String? scopeItemId) async {
    final names = statusNamesBySpace[spaceId] ?? const [];
    return BoardData(
      statuses: [
        for (final (order, name) in names.indexed)
          WorkItemStatus(id: '$spaceId-$name', name: name, order: order),
      ],
      swimlanes: [
        SwimlaneItems(
          lane: workItem('$spaceId-lane', spaceId: spaceId),
          cards: [
            workItem(
              '$spaceId-card',
              spaceId: spaceId,
              parentId: '$spaceId-lane',
              statusId: '$spaceId-${names.first}',
              tags: tags,
            ),
          ],
        ),
      ],
    );
  }

  @override
  Future<List<WorkItem>> loadAllItems(String spaceId) async => const [];

  @override
  Future<List<CustomField>> loadCustomFields(String spaceId) async => const [];

  @override
  Future<List<WorkItem>> queryItems(WorkItemQuery query) async => const [];

  @override
  Future<List<User>> loadUsers() async => const [];

  @override
  Future<WorkItem> getItem(String id) => throw UnimplementedError();

  @override
  Future<WorkItem> changeStatus(
    String cardId,
    String newStatusId, {
    required String? afterId,
    required int expectedVersion,
  }) => throw UnimplementedError();

  @override
  Future<WorkItem> reparentItem(
    String itemId,
    String newParentId, {
    required int expectedVersion,
  }) => throw UnimplementedError();

  @override
  Future<WorkItem> rescheduleItem(
    String itemId,
    DateTime? startDate,
    DateTime? endDate, {
    required int expectedVersion,
  }) => throw UnimplementedError();

  @override
  Future<void> createWorkItem({
    required String title,
    String? description,
    required String spaceId,
    required String? parentId,
    required String statusId,
  }) => throw UnimplementedError();

  @override
  Future<WorkItem> assign(
    String workItemId,
    String? userId, {
    required int expectedVersion,
  }) => throw UnimplementedError();

  @override
  Future<WorkItem> setTags(
    String workItemId,
    List<String> tags, {
    required int expectedVersion,
  }) => throw UnimplementedError();
}
