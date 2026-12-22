import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:weaver/core/network/api_endpoint.dart';
import 'package:weaver/core/network/json_api_client.dart';
import 'package:weaver/features/admin/data/admin_audit_log_repository.dart';
import 'package:weaver/features/admin/models/admin_audit_filter.dart';
import 'package:weaver/features/admin/models/admin_audit_page.dart';

@LazySingleton(as: AdminAuditLogRepository)
class ApiAdminAuditLogRepository implements AdminAuditLogRepository {
  ApiAdminAuditLogRepository(http.Client client, ApiEndpoint endpoint)
    : _api = JsonApiClient(client, endpoint);

  final JsonApiClient _api;

  @override
  Future<AdminAuditPage> list({
    required int offset,
    AdminAuditFilter filter = const AdminAuditFilter(),
  }) => _api.get(
    '/admin/audit-log',
    (json) => AdminAuditPage.fromJson(json as Map<String, dynamic>),
    query: {'offset': '$offset', ...filter.query},
    failureMessage: 'Failed to load the audit log',
  );
}
