import 'dart:async';

import 'package:flutter/material.dart';
import 'package:weaver/features/account/change_password_view_model.dart';

/// Changes the signed-in user's own password, confirming with a snackbar.
/// Completes with whether it was changed.
Future<bool> showChangePasswordDialog(
  BuildContext context,
  ChangePasswordViewModel viewModel,
) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final changed =
      await showDialog<bool>(
        context: context,
        builder: (_) => ChangePasswordDialog(viewModel: viewModel),
      ) ??
      false;
  if (changed) {
    messenger?.showSnackBar(const SnackBar(content: Text('Password changed.')));
  }
  return changed;
}

class ChangePasswordDialog extends StatefulWidget {
  const ChangePasswordDialog({super.key, required this.viewModel});

  final ChangePasswordViewModel viewModel;

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final _current = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _newPassword.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  /// Length is the server's rule, so its message is shown instead of a
  /// second copy here.
  bool get _isReady =>
      _current.text.isNotEmpty &&
      _newPassword.text.isNotEmpty &&
      _newPassword.text == _confirmation.text;

  String? get _mismatchError =>
      _confirmation.text.isNotEmpty && _newPassword.text != _confirmation.text
      ? 'The new passwords don’t match.'
      : null;

  Future<void> _submit() async {
    final changed = await widget.viewModel.submit(
      currentPassword: _current.text,
      newPassword: _newPassword.text,
    );
    if (changed && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final isSaving = widget.viewModel.isSaving;
        final error = widget.viewModel.error ?? _mismatchError;
        return AlertDialog(
          title: const Text('Change password'),
          content: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('This also signs you out on your other devices.'),
                  const SizedBox(height: 12),
                  _passwordField(_current, 'Current password', isSaving),
                  const SizedBox(height: 12),
                  _passwordField(
                    _newPassword,
                    'New password',
                    isSaving,
                    helperText: 'At least 12 characters.',
                  ),
                  const SizedBox(height: 12),
                  _passwordField(
                    _confirmation,
                    'Confirm new password',
                    isSaving,
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: isSaving || !_isReady
                  ? null
                  : () => unawaited(_submit()),
              child: Text(isSaving ? 'Saving…' : 'Change password'),
            ),
          ],
        );
      },
    );
  }

  Widget _passwordField(
    TextEditingController controller,
    String label,
    bool isSaving, {
    String? helperText,
  }) => TextField(
    controller: controller,
    enabled: !isSaving,
    obscureText: true,
    decoration: InputDecoration(labelText: label, helperText: helperText),
    onChanged: (_) => setState(() {}),
  );
}
