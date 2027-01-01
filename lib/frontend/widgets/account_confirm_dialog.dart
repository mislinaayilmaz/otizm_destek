import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/parent_pin.dart';

import 'package:otizm_destek/frontend/screens/entry/forgot_password_screen.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'error_text.dart';
import 'form_submit.dart';
import 'password_field.dart';
import 'typing.dart';

/// PIN olmadan ebeveyni doğrular: hesap açıksa şifresi, çocuğun kendi
/// telefonunda e-posta ve şifre sorulur. Doğrulanırsa eski PIN silinir ve
/// `true` döner.
Future<bool> confirmAccount(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => const _AccountConfirmDialog(),
  );
  return result ?? false;
}

class _AccountConfirmDialog extends ConsumerStatefulWidget {
  const _AccountConfirmDialog();

  @override
  ConsumerState<_AccountConfirmDialog> createState() =>
      _AccountConfirmDialogState();
}

class _AccountConfirmDialogState extends ConsumerState<_AccountConfirmDialog>
    with FormSubmit {
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final _signedIn = ref.read(authControllerProvider) != null;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final auth = ref.read(authControllerProvider.notifier);
    final pin = ref.read(parentPinProvider);
    final confirmed = await submit(() async {
      final error = _signedIn
          ? await auth.attempt((repo) => repo.confirmPassword(_password.text))
          : await auth.signIn(_email.text, _password.text);
      if (error == null) await pin.clear();
      return error;
    });
    if (confirmed && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.strings.confirmAccount),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_signedIn) ...[
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              inputFormatters: Typing.email,
              autocorrect: false,
              decoration: InputDecoration(labelText: context.strings.email),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          PasswordField(
            controller: _password,
            label: context.strings.accountPassword,
            onSubmitted: (_) => loading ? null : _submit(),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => openForgotPassword(
                context,
                ref.read(authControllerProvider)?.email ?? _email.text,
              ),
              child: Text(context.strings.forgotPassword),
            ),
          ),
          ErrorText(error),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.strings.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: loading ? null : _submit,
          child: Text(context.strings.confirm),
        ),
      ],
    );
  }
}
