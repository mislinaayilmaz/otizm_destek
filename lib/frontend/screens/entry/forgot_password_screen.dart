import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/credential_rules.dart';
import 'package:otizm_destek/backend/logic/verification_code.dart';
import 'package:otizm_destek/backend/models/verification.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Şifre yenilemeyi açar. Hem giriş ekranından hem de PIN'ini unutan ebeveynin
/// doğrulama penceresinden açılabildiği için bir yönlendirme adresi yoktur.
Future<void> openForgotPassword(BuildContext context, [String account = '']) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(builder: (_) => ForgotPasswordScreen(account: account)),
    );

/// Şifremi unuttum. E-postaya, yeni şifrenin yazılacağı sayfayı açan bir
/// bağlantı gider; telefona gelen kodla ise şifre burada belirlenir.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.account = ''});

  /// Giriş ekranında yazılmış e-posta veya telefon.
  final String account;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen>
    with FormSubmit {
  late final _account = TextEditingController(text: widget.account);
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  CodeChallenge? _challenge;
  String _code = '';

  @override
  void dispose() {
    for (final c in [_account, _password, _repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  AuthController get _auth => ref.read(authControllerProvider.notifier);

  Future<void> _send() async {
    final channel = CredentialRules.channelOf(_account.text);
    if (channel == null) return showError(context.strings.accountInvalid);
    CodeChallenge? challenge;
    final sent = await submit(
      () => _auth.attempt((repo) async {
        challenge = await repo.requestPasswordReset(channel, _account.text);
      }),
    );
    if (sent && mounted) setState(() => _challenge = challenge);
  }

  Future<void> _reset() async {
    final strings = context.strings;
    if (_code.length < VerificationCodePolicy.codeLength) {
      return showError(strings.codeMissing);
    }
    if (_password.text != _repeat.text) {
      return showError(strings.passwordsDiffer);
    }
    final changed = await submit(
      () => _auth.attempt(
        (repo) => repo.resetPassword(_challenge!, _code, _password.text),
      ),
    );
    if (!changed || !mounted) return;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 48,
        ),
        title: Text(strings.passwordChanged),
        content: Text(strings.passwordChangedDetail),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(strings.signIn),
          ),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  void _changeAccount() => setState(() {
    _challenge = null;
    _code = '';
    error = null;
  });

  @override
  Widget build(BuildContext context) {
    final challenge = _challenge;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          children: [
            Text(
              context.strings.forgotPassword,
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: AppSpacing.sm),
            ...switch (challenge?.delivery) {
              null => _accountStep(),
              CodeDelivery.emailLink => _linkStep(challenge!),
              CodeDelivery.sixDigitCode => _codeStep(challenge!),
            },
            if (challenge != null)
              TextButton(
                onPressed: _changeAccount,
                child: Text(context.strings.changeAccount),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _accountStep() => [
    Text(context.strings.forgotPasswordIntro),
    const SizedBox(height: AppSpacing.lg),
    AccountField(controller: _account, onSubmitted: (_) => _send()),
    ErrorText(error),
    const SizedBox(height: AppSpacing.lg),
    PrimaryButton(
      label: context.strings.send,
      loading: loading,
      onPressed: _send,
    ),
  ];

  List<Widget> _linkStep(CodeChallenge challenge) => [
    _SentCard(
      icon: Icons.mark_email_read_outlined,
      text: context.strings.resetLinkSent(challenge.maskedDestination),
    ),
    const SizedBox(height: AppSpacing.lg),
    Text(context.strings.resetLinkSteps),
    ErrorText(error),
    const SizedBox(height: AppSpacing.lg),
    PrimaryButton(
      label: context.strings.backToSignIn,
      onPressed: () => Navigator.of(context).pop(),
    ),
    const SizedBox(height: AppSpacing.sm),
    _resend(challenge),
  ];

  List<Widget> _codeStep(CodeChallenge challenge) {
    final strings = context.strings;
    return [
      _SentCard(
        icon: Icons.sms_outlined,
        text: strings.codeSentTo(challenge.maskedDestination),
      ),
      const SizedBox(height: AppSpacing.lg),
      CodeInput(onChanged: (code) => _code = code),
      Align(alignment: Alignment.centerRight, child: _resend(challenge)),
      const SizedBox(height: AppSpacing.sm),
      PasswordField(
        controller: _password,
        label: strings.newPassword,
        newPassword: true,
        helper: strings.passwordRule,
      ),
      const SizedBox(height: AppSpacing.md),
      PasswordField(
        controller: _repeat,
        label: strings.newPasswordAgain,
        newPassword: true,
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(
        strings.neverShareCode,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      ErrorText(error),
      const SizedBox(height: AppSpacing.lg),
      PrimaryButton(
        label: strings.changePassword,
        loading: loading,
        onPressed: _reset,
      ),
      const SizedBox(height: AppSpacing.sm),
    ];
  }

  Widget _resend(CodeChallenge challenge) => ResendButton(
    availableAt: challenge.resendAvailableAt,
    onPressed: loading ? null : _send,
  );
}

/// "Kayıtlıysa … adresine gönderdik" kartı.
class _SentCard extends StatelessWidget {
  const _SentCard({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.primarySoft,
    borderColor: AppColors.primarySoft,
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Row(
      children: [
        Icon(icon, color: AppColors.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
