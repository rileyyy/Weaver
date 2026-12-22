import 'package:injectable/injectable.dart';
import 'package:weaver/core/network/api_exception.dart';
import 'package:weaver/core/presentation/view_model.dart';
import 'package:weaver/features/account/data/account_repository.dart';
import 'package:weaver/features/auth/data/auth_session_store.dart';

@injectable
class ChangePasswordViewModel extends ViewModel {
  ChangePasswordViewModel(this._repository, this._sessionStore);

  static const fallbackError = 'Could not change the password. Try again.';

  final AccountRepository _repository;
  final AuthSessionStore _sessionStore;

  bool isSaving = false;
  String? error;

  /// Returns whether the password was changed.
  Future<bool> submit({
    required String currentPassword,
    required String newPassword,
  }) async {
    isSaving = true;
    error = null;
    notifyIfActive();

    try {
      final session = await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      // The server signed out every session, this one included, so the
      // fresh one has to replace it or the next refresh would sign us out.
      await _sessionStore.setSession(session);
      return true;
    } on ApiException catch (e) {
      error = _messageFor(e);
      return false;
    } finally {
      isSaving = false;
      notifyIfActive();
    }
  }

  /// A wrong current password, a password the policy refuses and too many
  /// attempts all come back with a message the user can act on.
  static String _messageFor(ApiException e) => switch (e.statusCode) {
    400 || 429 => e.detail ?? fallbackError,
    _ => fallbackError,
  };
}
