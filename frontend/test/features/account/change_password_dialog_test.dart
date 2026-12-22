import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/features/account/change_password_dialog.dart';
import 'package:weaver/features/account/change_password_view_model.dart';
import 'package:weaver/features/auth/data/auth_session_store.dart';

import '../auth/fakes/fake_auth_repository.dart';
import '../auth/fakes/in_memory_token_store.dart';
import 'fakes/fake_account_repository.dart';

void main() {
  late FakeAccountRepository repository;
  late ChangePasswordViewModel viewModel;
  bool? result;

  setUp(() {
    repository = FakeAccountRepository();
    viewModel = ChangePasswordViewModel(
      repository,
      AuthSessionStore(FakeAuthRepository(), InMemoryTokenStore()),
    );
    result = null;
  });

  tearDown(() => viewModel.dispose());

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  result = await showChangePasswordDialog(context, viewModel),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> fill(
    WidgetTester tester, {
    String current = 'old password',
    String newPassword = 'a new password!',
    String? confirmation,
  }) async {
    await tester.enterText(
      find.widgetWithText(TextField, 'Current password'),
      current,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'New password'),
      newPassword,
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Confirm new password'),
      confirmation ?? newPassword,
    );
    await tester.pump();
  }

  Finder submitButton() => find.widgetWithText(FilledButton, 'Change password');

  testWidgets("can't be submitted until every field is filled in", (
    tester,
  ) async {
    await open(tester);

    expect(tester.widget<FilledButton>(submitButton()).onPressed, isNull);
  });

  testWidgets("says when the new passwords differ, and won't submit", (
    tester,
  ) async {
    await open(tester);

    await fill(tester, confirmation: 'something else');

    expect(find.text('The new passwords don’t match.'), findsOneWidget);
    expect(tester.widget<FilledButton>(submitButton()).onPressed, isNull);
  });

  testWidgets('a change closes the dialog and confirms with a snackbar', (
    tester,
  ) async {
    await open(tester);
    await fill(tester);

    await tester.tap(submitButton());
    await tester.pumpAndSettle();

    expect(repository.calls, [('old password', 'a new password!')]);
    expect(result, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Password changed.'), findsOneWidget);
  });

  testWidgets("a refusal stays open and shows the server's reason", (
    tester,
  ) async {
    repository.error = const ApiException(
      'x',
      statusCode: 400,
      detail: 'The current password is incorrect.',
    );
    await open(tester);
    await fill(tester);

    await tester.tap(submitButton());
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('The current password is incorrect.'), findsOneWidget);
    expect(find.text('Password changed.'), findsNothing);
  });

  testWidgets('cancelling changes nothing', (tester) async {
    await open(tester);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result, isFalse);
    expect(repository.calls, isEmpty);
  });
}
