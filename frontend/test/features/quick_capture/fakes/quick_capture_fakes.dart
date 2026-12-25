import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/features/quick_capture/data/capture_space_store.dart';
import 'package:weaver/shared/data/current_user.dart';
import 'package:weaver/shared/data/space_repository.dart';
import 'package:weaver/shared/data/status_repository.dart';
import 'package:weaver/shared/models/space.dart';
import 'package:weaver/shared/models/work_item_status.dart';

class FakeSpaceRepository implements SpaceRepository {
  List<Space> spaces = const [
    Space(id: 'home', name: 'Home'),
    Space(id: 'software', name: 'Software'),
  ];
  ApiException? error;

  @override
  Future<List<Space>> loadSpaces() async {
    if (error case final ApiException e) throw e;
    return spaces;
  }
}

class FakeStatusRepository implements StatusRepository {
  Map<String, List<WorkItemStatus>> bySpace = {
    'home': const [
      WorkItemStatus(id: 'home-todo', name: 'To do', order: 0),
      WorkItemStatus(id: 'home-done', name: 'Done', order: 1),
    ],
    'software': const [
      WorkItemStatus(id: 'sw-backlog', name: 'Backlog', order: 0),
    ],
  };

  @override
  Future<List<WorkItemStatus>> loadStatuses(String spaceId) async =>
      bySpace[spaceId] ?? const [];

  @override
  void invalidate() {}
}

class InMemoryCaptureSpaceStore implements CaptureSpaceStore {
  final Map<String, String> saved = {};

  @override
  Future<String?> read(String userId) async => saved[userId];

  @override
  Future<void> write(String userId, String spaceId) async =>
      saved[userId] = spaceId;
}

class FakeCurrentUser implements CurrentUser {
  const FakeCurrentUser(this.currentUserId);

  @override
  final String? currentUserId;
}
