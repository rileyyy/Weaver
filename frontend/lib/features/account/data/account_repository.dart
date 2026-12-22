import 'package:weaver/features/auth/models/auth_session.dart';

/// The signed-in user's own account.
abstract class AccountRepository {
  /// Returns the fresh session the server issues in place of every existing
  /// one, the caller's included.
  Future<AuthSession> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}
