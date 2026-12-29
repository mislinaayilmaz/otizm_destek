import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/parent_pin.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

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

class _AccountConfirmDialogState extends ConsumerState<_AccountConfirmDialog> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final _signedIn = ref.read(authControllerProvider) != null;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final auth = ref.read(authControllerProvider.notifier);
    final pin = ref.read(parentPinProvider);
    final error = _signedIn
        ? await auth.attempt((repo) => repo.confirmPassword(_password.text))
        : await auth.signIn(_email.text, _password.text);
    if (error == null) await pin.clear();
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Ebeveyn hesabınızı doğrulayın'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_signedIn) ...[
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'E-posta'),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          TextField(
            controller: _password,
            obscureText: true,
            autofillHints: const [AutofillHints.password],
            decoration: const InputDecoration(labelText: 'Hesap şifresi'),
            onSubmitted: (_) => _busy ? null : _submit(),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(_error!, style: const TextStyle(color: AppColors.danger)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: _busy ? null : _submit,
          child: const Text('Onayla'),
        ),
      ],
    );
  }
}
