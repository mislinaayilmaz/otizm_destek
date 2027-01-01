import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/verification.dart';
import 'package:otizm_destek/backend/repositories/auth_repository.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

// Bilgilerimi güncelle ekranından açılan formlar: e-posta, telefon, şifre.

/// Bottom sheet başlığı + içerik düzeni.
class _FormSheet extends StatelessWidget {
  const _FormSheet({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.lg),
        ...children,
      ],
    );
  }
}

/// Bütün alanlar doldurulunca açılan ana düğme.
class _FilledFormButton extends StatelessWidget {
  const _FilledFormButton({
    required this.fields,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final List<TextEditingController> fields;
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge(fields),
    builder: (_, _) => PrimaryButton(
      label: label,
      loading: loading,
      onPressed: fields.every((field) => field.text.trim().isNotEmpty)
          ? onPressed
          : null,
    ),
  );
}

class EmailForm extends ConsumerStatefulWidget {
  const EmailForm({super.key, required this.onDone});

  final ValueChanged<String> onDone;

  @override
  ConsumerState<EmailForm> createState() => _EmailFormState();
}

class _EmailFormState extends ConsumerState<EmailForm> with FormSubmit {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    EmailChange? result;
    final changed = await submit(
      () => ref.read(authControllerProvider.notifier).attempt((repo) async {
        result = await repo.changeEmail(
          newEmail: _email.text,
          currentPassword: _password.text,
        );
      }),
    );
    if (!changed || !mounted) return;
    Navigator.of(context).pop();
    widget.onDone(
      result == EmailChange.pendingVerification
          ? context.strings.emailLinkSent
          : context.strings.emailUpdated,
    );
  }

  @override
  Widget build(BuildContext context) {
    return _FormSheet(
      title: context.strings.changeEmail,
      children: [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          inputFormatters: Typing.email,
          decoration: InputDecoration(
            labelText: context.strings.newEmail,
            prefixIcon: Icon(Icons.mail_outline_rounded),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PasswordField(
          controller: _password,
          label: context.strings.currentPassword,
        ),
        ErrorText(error),
        const SizedBox(height: AppSpacing.lg),
        _FilledFormButton(
          fields: [_email, _password],
          label: context.strings.save,
          loading: loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class PhoneForm extends ConsumerStatefulWidget {
  const PhoneForm({super.key, required this.onDone});

  final ValueChanged<String> onDone;

  @override
  ConsumerState<PhoneForm> createState() => _PhoneFormState();
}

class _PhoneFormState extends ConsumerState<PhoneForm> with FormSubmit {
  final _phone = TextEditingController();
  CodeChallenge? _challenge;
  String _code = '';

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    CodeChallenge? challenge;
    final sent = await submit(
      () => ref.read(authControllerProvider.notifier).attempt((repo) async {
        challenge = await repo.sendPhoneCode(_phone.text);
      }),
    );
    if (sent && mounted) setState(() => _challenge = challenge);
  }

  Future<void> _confirm() async {
    final confirmed = await submit(
      () => ref
          .read(authControllerProvider.notifier)
          .attempt((repo) => repo.confirmPhone(_challenge!, _code)),
    );
    if (!confirmed || !mounted) return;
    Navigator.of(context).pop();
    widget.onDone(context.strings.phoneAdded);
  }

  @override
  Widget build(BuildContext context) {
    final challenge = _challenge;
    return _FormSheet(
      title: challenge == null
          ? context.strings.phoneNumber
          : context.strings.enterSmsCode,
      children: [
        if (challenge == null)
          PhoneField(controller: _phone)
        else ...[
          Text(
            context.strings.smsCodeSentTo(challenge.maskedDestination),
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          CodeInput(onChanged: (v) => _code = v),
        ],
        ErrorText(error),
        const SizedBox(height: AppSpacing.lg),
        _FilledFormButton(
          fields: [_phone],
          label: challenge == null
              ? context.strings.sendCode
              : context.strings.verify,
          loading: loading,
          onPressed: challenge == null ? _send : _confirm,
        ),
      ],
    );
  }
}

class PasswordForm extends ConsumerStatefulWidget {
  const PasswordForm({super.key, required this.onDone});

  final ValueChanged<String> onDone;

  @override
  ConsumerState<PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends ConsumerState<PasswordForm> with FormSubmit {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_next.text != _repeat.text) {
      return showError(context.strings.newPasswordsDiffer);
    }
    final changed = await submit(
      () => ref
          .read(authControllerProvider.notifier)
          .attempt(
            (repo) => repo.changePassword(
              currentPassword: _current.text,
              newPassword: _next.text,
            ),
          ),
    );
    if (!changed || !mounted) return;
    Navigator.of(context).pop();
    widget.onDone(context.strings.passwordChangedShort);
  }

  @override
  Widget build(BuildContext context) {
    return _FormSheet(
      title: context.strings.changePassword,
      children: [
        PasswordField(
          controller: _current,
          label: context.strings.currentPassword,
        ),
        const SizedBox(height: AppSpacing.md),
        PasswordField(
          controller: _next,
          label: context.strings.newPassword,
          newPassword: true,
          helper: context.strings.passwordRule,
        ),
        const SizedBox(height: AppSpacing.md),
        PasswordField(
          controller: _repeat,
          label: context.strings.newPasswordAgain,
          newPassword: true,
        ),
        ErrorText(error),
        const SizedBox(height: AppSpacing.lg),
        _FilledFormButton(
          fields: [_current, _next, _repeat],
          label: context.strings.changePassword,
          loading: loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
