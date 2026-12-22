import 'dart:async';

import 'package:weaver/features/account/data/account_repository.dart';
import 'package:weaver/features/auth/models/auth_session.dart';

import '../../auth/fakes/fake_auth_repository.dart';

class FakeAccountRepository implements AccountRepository {
  Exception? error;
  final List<(String, String)> calls = [];

  /// When set, [changePassword] waits on it, so a test can observe the
  /// in-flight state.
  Completer<void>? gate;

  @override
  Future<AuthSession> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    calls.add((currentPassword, newPassword));
    await gate?.future;
    final error = this.error;
    if (error != null) throw error;
    return fakeSession('alice-after-change');
  }
}
