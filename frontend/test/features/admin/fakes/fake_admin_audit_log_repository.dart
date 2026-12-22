import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/features/admin/data/admin_audit_log_repository.dart';
import 'package:weaver/features/admin/models/admin_audit_entry.dart';
import 'package:weaver/features/admin/models/admin_audit_filter.dart';
import 'package:weaver/features/admin/models/admin_audit_page.dart';

AdminAuditEntry auditEntry(
  int id, {
  String actorId = 'alice-id',
  String actorName = 'alice',
  String action = 'user.renamed',
  String targetType = 'user',
  String? targetName = 'Morgan',
  Object? details = const {'before': 'member', 'after': 'Morgan'},
  DateTime? at,
}) => AdminAuditEntry(
  id: id,
  at: at ?? DateTime(2026, 12, 22, 9, 30),
  actorUserId: actorId,
  actorUsername: actorName,
  action: action,
  targetType: targetType,
  targetId: 'target-$id',
  targetName: targetName,
  details: details,
);

/// Serves [entries] [pageSize] at a time, newest first as given, keeping
/// only those [AdminAuditFilter] lets through, as the server does.
class FakeAdminAuditLogRepository implements AdminAuditLogRepository {
  FakeAdminAuditLogRepository(this.entries, {this.pageSize = 50});

  List<AdminAuditEntry> entries;
  final int pageSize;
  ApiException? error;
  final List<String> calls = [];

  @override
  Future<AdminAuditPage> list({
    required int offset,
    AdminAuditFilter filter = const AdminAuditFilter(),
  }) async {
    calls.add('list $offset ${filter.query}');
    if (error case final error?) throw error;
    final matching = entries
        .where(
          (e) =>
              (filter.actorId == null || e.actorUserId == filter.actorId) &&
              (filter.action == null || e.action == filter.action),
        )
        .toList();
    final end = (offset + pageSize).clamp(0, matching.length);
    return AdminAuditPage(
      entries: matching.sublist(offset.clamp(0, matching.length), end),
      nextOffset: end < matching.length ? end : null,
    );
  }
}
