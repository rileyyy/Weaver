import 'package:weaver/features/admin/models/admin_audit_entry.dart';

/// One page of the audit log, newest first. [nextOffset] is null on the last
/// page.
class AdminAuditPage {
  const AdminAuditPage({required this.entries, this.nextOffset});

  factory AdminAuditPage.fromJson(Map<String, dynamic> json) => AdminAuditPage(
    entries: [
      for (final entry in json['entries'] as List<dynamic>)
        AdminAuditEntry.fromJson(entry as Map<String, dynamic>),
    ],
    nextOffset: json['nextOffset'] as int?,
  );

  final List<AdminAuditEntry> entries;
  final int? nextOffset;
}
