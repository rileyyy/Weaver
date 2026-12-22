import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:weaver/core/network/api_endpoint.dart';
import 'package:weaver/core/network/json_api_client.dart';
import 'package:weaver/features/account/data/account_repository.dart';
import 'package:weaver/features/auth/models/auth_session.dart';

/// Unlike [ApiAuthRepository] this goes through the token-attaching client:
/// changing a password needs the caller to be signed in.
@LazySingleton(as: AccountRepository)
class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository(http.Client client, ApiEndpoint endpoint)
    : _api = JsonApiClient(client, endpoint);

  final JsonApiClient _api;

  @override
  Future<AuthSession> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _api.post(
    '/auth/password',
    {'currentPassword': currentPassword, 'newPassword': newPassword},
    (json) => AuthSession.fromJson(json as Map<String, dynamic>),
    failureMessage: 'Failed to change the password',
  );
}
