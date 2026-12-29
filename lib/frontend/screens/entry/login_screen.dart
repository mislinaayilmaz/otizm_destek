import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/logic/credential_rules.dart';
import 'package:otizm_destek/backend/logic/verification_code.dart';
import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/models/verification.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/bulut_character.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'forgot_password_screen.dart';

/// Uygulamanın ilk ekranı: e-posta ve şifreyle ya da telefona gelen kodla
/// giriş; kayıt, şifre yenileme ve çocuğun telefonunu eşleştirme buradan açılır.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with FormSubmit {
  AuthController get _auth => ref.read(authControllerProvider.notifier);

  late final String? _signInAgain = _auth.emailToSignInAgain;
  late final _account = TextEditingController(text: _signInAgain);
  final _password = TextEditingController();
  String _code = '';

  /// Telefona gönderilen kod; `null` ise hesap yazılıyor.
  CodeChallenge? _challenge;

  @override
  void dispose() {
    _account.dispose();
    _password.dispose();
    super.dispose();
  }

  bool get _isPhone =>
      CredentialRules.channelOf(_account.text) == CodeChannel.phone;

  // Başarılı girişte router ebeveyn alanının kilidine yönlendirir.

  Future<void> _signIn() async {
    if (!CredentialRules.isEmail(_account.text)) {
      return showError(context.strings.accountInvalid);
    }
    if (_password.text.isEmpty) {
      return showError(context.strings.passwordMissing);
    }
    await submit(() => _auth.signIn(_account.text, _password.text));
  }

  Future<void> _sendCode() async {
    CodeChallenge? challenge;
    final sent = await submit(
      () => _auth.attempt((repo) async {
        challenge = await repo.requestSignInCode(_account.text);
      }),
    );
    if (sent && mounted) setState(() => _challenge = challenge);
  }

  Future<void> _signInWithCode() async {
    if (_code.length < VerificationCodePolicy.codeLength) {
      return showError(context.strings.codeMissing);
    }
    await submit(() => _auth.signInWithCode(_challenge!, _code));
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
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.page,
          children: [
            const SizedBox(height: AppSpacing.lg),
            const Center(child: BulutCharacter(size: 112)),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Otizm Destek',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: AppSpacing.xl),
            if (challenge == null)
              ..._accountStep()
            else
              ..._codeStep(challenge),
          ],
        ),
      ),
    );
  }

  List<Widget> _accountStep() {
    final strings = context.strings;
    return [
      if (_signInAgain != null) ...[
        Text(strings.signInAgain, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.lg),
      ],
      AccountField(
        controller: _account,
        onChanged: (_) => setState(() => error = null),
      ),
      const SizedBox(height: AppSpacing.md),
      if (_isPhone)
        Text(strings.smsInsteadOfPassword)
      else ...[
        PasswordField(controller: _password, onSubmitted: (_) => _signIn()),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => openForgotPassword(context, _account.text),
            child: Text(strings.forgotPassword),
          ),
        ),
      ],
      ErrorText(error),
      const SizedBox(height: AppSpacing.md),
      PrimaryButton(
        label: _isPhone ? strings.sendCode : strings.signIn,
        loading: loading,
        onPressed: _isPhone ? _sendCode : _signIn,
      ),
      const SizedBox(height: AppSpacing.sm),
      TextButton(
        onPressed: () => context.go(Routes.register),
        child: Text(strings.signUpPrompt),
      ),
      const SizedBox(height: AppSpacing.md),
      const Divider(),
      const SizedBox(height: AppSpacing.md),
      OutlinedButton.icon(
        onPressed: () =>
            ref.read(deviceModeProvider.notifier).select(DeviceMode.child),
        icon: const Icon(Icons.child_care_rounded),
        label: Text(strings.childWillUsePhone),
      ),
    ];
  }

  List<Widget> _codeStep(CodeChallenge challenge) {
    final strings = context.strings;
    return [
      Text(strings.codeSentTo(challenge.maskedDestination)),
      const SizedBox(height: AppSpacing.lg),
      CodeInput(onChanged: (code) => _code = code),
      Align(
        alignment: Alignment.centerRight,
        child: ResendButton(
          availableAt: challenge.resendAvailableAt,
          onPressed: loading ? null : _sendCode,
        ),
      ),
      ErrorText(error),
      const SizedBox(height: AppSpacing.md),
      PrimaryButton(
        label: strings.signIn,
        loading: loading,
        onPressed: _signInWithCode,
      ),
      const SizedBox(height: AppSpacing.sm),
      TextButton(onPressed: _changeAccount, child: Text(strings.changeAccount)),
    ];
  }
}
