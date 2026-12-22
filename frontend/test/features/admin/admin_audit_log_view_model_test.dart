import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/features/admin/admin_audit_log_view_model.dart';

import 'fakes/fake_admin_audit_log_repository.dart';

void main() {
  late FakeAdminAuditLogRepository repository;
  late AdminAuditLogViewModel viewModel;

  setUp(() {
    repository = FakeAdminAuditLogRepository([
      auditEntry(3, action: 'space.created', targetName: 'Garden'),
      auditEntry(2, actorId: 'bob-id', actorName: 'bob'),
      auditEntry(1),
    ], pageSize: 2);
    viewModel = AdminAuditLogViewModel(repository);
  });

  tearDown(() => viewModel.dispose());

  test('load reads the first page', () async {
    await viewModel.load();

    expect(viewModel.entries.map((e) => e.id), [3, 2]);
    expect(viewModel.hasMore, isTrue);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.loadError, isNull);
  });

  test('loadMore appends the next page until there are no more', () async {
    await viewModel.load();

    await viewModel.loadMore();

    expect(viewModel.entries.map((e) => e.id), [3, 2, 1]);
    expect(viewModel.hasMore, isFalse);
    expect(repository.calls, ['list 0 {}', 'list 2 {}']);
  });

  test('a failed load says so', () async {
    repository.error = const ApiException('boom', statusCode: 500);

    await viewModel.load();

    expect(viewModel.loadError, isNotNull);
    expect(viewModel.entries, isEmpty);
  });

  test('a failed loadMore keeps the entries already shown', () async {
    await viewModel.load();
    repository.error = const ApiException('boom', statusCode: 500);

    await viewModel.loadMore();

    expect(viewModel.entries, hasLength(2));
    expect(viewModel.loadMoreError, isNotNull);
    expect(viewModel.hasMore, isTrue);
  });

  test(
    "showOnlyActorOf reloads from the start with that entry's admin",
    () async {
      await viewModel.load();
      final bobs = viewModel.entries.firstWhere(
        (e) => e.actorUsername == 'bob',
      );

      await viewModel.showOnlyActorOf(bobs);

      expect(viewModel.entries.map((e) => e.id), [2]);
      expect(viewModel.filter.actorName, 'bob');
      expect(repository.calls.last, 'list 0 {actorId: bob-id}');
    },
  );

  test('the admin and action filters combine, and clear separately', () async {
    await viewModel.load();
    final renamed = viewModel.entries.firstWhere((e) => e.id == 2);

    await viewModel.showOnlyActionOf(renamed);
    expect(viewModel.entries.map((e) => e.id), [2, 1]);

    await viewModel.showOnlyActorOf(viewModel.entries.last);
    expect(viewModel.entries.map((e) => e.id), [1]);

    await viewModel.clearActionFilter();
    expect(viewModel.entries.map((e) => e.id), [3, 1]);
    expect(viewModel.filter.action, isNull);

    await viewModel.clearActorFilter();
    expect(viewModel.filter.isEmpty, isTrue);
    expect(viewModel.entries.map((e) => e.id), [3, 2]);
  });
}
