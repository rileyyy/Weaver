import 'package:weaver/features/admin/models/admin_audit_filter.dart';
import 'package:weaver/features/admin/models/admin_audit_page.dart';

/// The admin audit log, read-only. Needs an admin; the server answers 403
/// otherwise.
abstract class AdminAuditLogRepository {
  /// Newest first, in pages the server sizes, narrowed by [filter].
  Future<AdminAuditPage> list({
    required int offset,
    AdminAuditFilter filter = const AdminAuditFilter(),
  });
}
