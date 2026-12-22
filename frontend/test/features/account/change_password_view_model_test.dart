import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/core/network/network_exception.dart';
import 'package:weaver/features/account/change_password_view_model.dart';
import 'package:weaver/features/auth/data/auth_session_store.dart';

import '../auth/fakes/fake_auth_repository.dart';
import '../auth/fakes/in_memory_token_store.dart';
import 'fakes/fake_account_repository.dart';

void main() {
  late FakeAccountRepository repository;
  late InMemoryTokenStore tokenStore;
  late AuthSessionStore sessionStore;
  late ChangePasswordViewModel viewModel;

  setUp(() async {
    repository = FakeAccountRepository();
    tokenStore = InMemoryTokenStore();
    sessionStore = AuthSessionStore(FakeAuthRepository(), tokenStore);
    await sessionStore.setSession(fakeSession('alice'));
    viewModel = ChangePasswordViewModel(repository, sessionStore);
  });

  tearDown(() => viewModel.dispose());

  Future<bool> submit() =>
      viewModel.submit(currentPassword: 'old one', newPassword: 'new one');

  test('a change replaces the session with the fresh one', () async {
    final changed = await submit();

    expect(changed, isTrue);
    expect(repository.calls, [('old one', 'new one')]);
    expect(
      sessionStore.current?.refreshToken,
      'refresh-for-alice-after-change',
    );
    expect(tokenStore.token, 'refresh-for-alice-after-change');
    expect(viewModel.error, isNull);
  });

  test("a refusal shows the server's reason and keeps the session", () async {
    repository.error = const ApiException(
      'The current password is incorrect. (400).',
      statusCode: 400,
      detail: 'The current password is incorrect.',
    );

    final changed = await submit();

    expect(changed, isFalse);
    expect(viewModel.error, 'The current password is incorrect.');
    expect(sessionStore.current?.refreshToken, 'refresh-for-alice');
  });

  test("too many attempts shows the server's wait message", () async {
    repository.error = const ApiException(
      'x',
      statusCode: 429,
      detail: 'Too many sign-in attempts. Wait a minute and try again.',
    );

    await submit();

    expect(viewModel.error, contains('Wait a minute'));
  });

  test('any other failure shows the generic message', () async {
    repository.error = const NetworkException();

    await submit();

    expect(viewModel.error, ChangePasswordViewModel.fallbackError);
  });

  test('is saving while the request is in flight', () async {
    repository.gate = Completer<void>();

    final pending = submit();
    expect(viewModel.isSaving, isTrue);
    repository.gate!.complete();
    await pending;

    expect(viewModel.isSaving, isFalse);
  });
}
