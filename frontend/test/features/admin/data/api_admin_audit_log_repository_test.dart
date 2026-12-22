import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weaver/features/admin/data/api_admin_audit_log_repository.dart';
import 'package:weaver/features/admin/models/admin_audit_filter.dart';

import '../../../core/network/fakes/fixed_api_endpoint.dart';

const _endpoint = FixedApiEndpoint('http://backend.test/api');

Map<String, dynamic> _entryJson({Object? details}) => {
  'id': 7,
  'createdAtUtc': '2026-12-22T09:30:00Z',
  'actorUserId': 'alice-id',
  'actorUsername': 'alice',
  'action': 'user.renamed',
  'targetType': 'user',
  'targetId': 'u1',
  'targetName': 'Morgan',
  'details': details,
};

void main() {
  late List<http.Request> requests;
  late ApiAdminAuditLogRepository repository;

  void serve(List<Map<String, dynamic>> entries, {int? nextOffset}) {
    final client = MockClient((request) async {
      requests.add(request);
      return http.Response(
        jsonEncode({'entries': entries, 'nextOffset': nextOffset}),
        200,
      );
    });
    repository = ApiAdminAuditLogRepository(client, _endpoint);
  }

  setUp(() => requests = []);

  test('list asks for a page at an offset and reads each entry', () async {
    serve([
      _entryJson(details: {'before': 'member', 'after': 'Morgan'}),
    ], nextOffset: 50);

    final page = await repository.list(offset: 0);

    final entry = page.entries.single;
    expect(requests.single.url.path, '/api/admin/audit-log');
    expect(requests.single.url.queryParameters, {'offset': '0'});
    expect(page.nextOffset, 50);
    expect(entry.at, DateTime.utc(2026, 12, 22, 9, 30).toLocal());
    expect(entry.actorUsername, 'alice');
    expect(entry.actionLabel, 'Renamed user');
    expect(entry.targetLabel, 'Morgan');
    expect(entry.detailsText, contains('"after": "Morgan"'));
  });

  test('list sends the filter as query parameters', () async {
    serve([]);

    await repository.list(
      offset: 50,
      filter: const AdminAuditFilter(
        actorId: 'alice-id',
        actorName: 'alice',
        action: 'user.renamed',
      ),
    );

    expect(requests.single.url.queryParameters, {
      'offset': '50',
      'actorId': 'alice-id',
      'action': 'user.renamed',
    });
  });

  test('an entry without details has no details text', () async {
    serve([_entryJson()]);

    final page = await repository.list(offset: 0);

    expect(page.entries.single.detailsText, isNull);
    expect(page.nextOffset, isNull);
  });
}
