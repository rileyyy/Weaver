import 'dart:convert';

import 'package:weaver/core/network/api_dates.dart';
import 'package:weaver/features/admin/models/admin_audit_action.dart';

/// One admin action from the audit log. The admin's and target's names are
/// as they were at the time, so a later rename or delete doesn't change them.
class AdminAuditEntry {
  const AdminAuditEntry({
    required this.id,
    required this.at,
    required this.actorUserId,
    required this.actorUsername,
    required this.action,
    required this.targetType,
    this.targetId,
    this.targetName,
    this.details,
  });

  factory AdminAuditEntry.fromJson(Map<String, dynamic> json) =>
      AdminAuditEntry(
        id: json['id'] as int,
        at: parseApiTimestamp(json['createdAtUtc'] as String),
        actorUserId: json['actorUserId'] as String,
        actorUsername: json['actorUsername'] as String,
        action: json['action'] as String,
        targetType: json['targetType'] as String,
        targetId: json['targetId'] as String?,
        targetName: json['targetName'] as String?,
        details: json['details'],
      );

  final int id;
  final DateTime at;
  final String actorUserId;
  final String actorUsername;

  /// The server's stable code, such as `user.renamed`; filter on this.
  final String action;
  final String targetType;
  final String? targetId;
  final String? targetName;

  /// Decoded JSON, usually `{before, after}`; null when there's nothing more
  /// to say than the action itself.
  final Object? details;

  String get actionLabel => describeAdminAuditAction(action);

  /// The server settings have no name, so their kind stands in for one.
  String get targetLabel => targetName ?? _targetTypeLabels[targetType] ?? '';

  /// [details] indented for reading, or null when there are none.
  String? get detailsText => details == null
      ? null
      : const JsonEncoder.withIndent('  ').convert(details);

  static const _targetTypeLabels = {'serverSettings': 'Server settings'};
}
