import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/features/account/data/api_account_repository.dart';

import '../../../core/network/fakes/fixed_api_endpoint.dart';

http.Response _json(Object body, {int statusCode = 200}) => http.Response(
  jsonEncode(body),
  statusCode,
  headers: {'content-type': 'application/json'},
);

void main() {
  const endpoint = FixedApiEndpoint('http://backend.test/api');

  test('posts both passwords and parses the fresh session', () async {
    http.Request? sent;
    final client = MockClient((request) async {
      sent = request;
      return _json({
        'accessToken': 'access-new',
        'accessTokenExpiresAtUtc': '2026-01-01T00:15:00Z',
        'refreshToken': 'refresh-new',
        'user': {
          'id': 'user-1',
          'username': 'alice',
          'kind': 'Human',
          'isAdmin': false,
        },
      });
    });

    final session = await ApiAccountRepository(
      client,
      endpoint,
    ).changePassword(currentPassword: 'old one', newPassword: 'new one');

    expect(sent!.method, 'POST');
    expect(sent!.url.path, '/api/auth/password');
    expect(jsonDecode(sent!.body), {
      'currentPassword': 'old one',
      'newPassword': 'new one',
    });
    expect(session.refreshToken, 'refresh-new');
  });

  test("a refusal carries the server's detail", () async {
    final client = MockClient(
      (_) async => _json({
        'detail': 'The current password is incorrect.',
      }, statusCode: 400),
    );

    await expectLater(
      ApiAccountRepository(
        client,
        endpoint,
      ).changePassword(currentPassword: 'wrong', newPassword: 'new one'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'statusCode', 400)
            .having(
              (e) => e.detail,
              'detail',
              'The current password is incorrect.',
            ),
      ),
    );
  });
}
