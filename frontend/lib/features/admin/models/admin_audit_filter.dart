import 'package:weaver/features/admin/models/admin_audit_entry.dart';

/// Which audit log entries to show: optionally only one admin's, and only
/// one action's. The admin's name is kept for the filter's chip.
class AdminAuditFilter {
  const AdminAuditFilter({this.actorId, this.actorName, this.action});

  final String? actorId;
  final String? actorName;
  final String? action;

  bool get isEmpty => actorId == null && action == null;

  AdminAuditFilter withActorOf(AdminAuditEntry entry) => AdminAuditFilter(
    actorId: entry.actorUserId,
    actorName: entry.actorUsername,
    action: action,
  );

  AdminAuditFilter withActionOf(AdminAuditEntry entry) => AdminAuditFilter(
    actorId: actorId,
    actorName: actorName,
    action: entry.action,
  );

  AdminAuditFilter withoutActor() => AdminAuditFilter(action: action);

  AdminAuditFilter withoutAction() =>
      AdminAuditFilter(actorId: actorId, actorName: actorName);

  /// The query parameters the server filters by.
  Map<String, String> get query => {'actorId': ?actorId, 'action': ?action};
}
