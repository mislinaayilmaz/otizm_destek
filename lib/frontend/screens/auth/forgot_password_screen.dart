import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/verification.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Şifremi unuttum: e-posta veya doğrulanmış telefon numarasına kod gönderilir;
/// kod doğrulanınca yeni şifre belirlenir.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _destination = TextEditingController();
  final _link = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  CodeChannel _channel = CodeChannel.email;
  CodeChallenge? _challenge;
  String _code = '';
  bool _loading = false;
  String? _error;
  Timer? _ticker;

  @override
  void dispose() {
    _ticker?.cancel();
    for (final c in [_destination, _link, _password, _repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  AuthController get _auth => ref.read(authControllerProvider.notifier);

  Future<void> _send() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    CodeChallenge? challenge;
    final error = await _auth.attempt((repo) async {
      challenge = await repo.requestPasswordReset(_channel, _destination.text);
    });
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
      if (challenge != null) _challenge = challenge;
    });
    // Yeniden gönderme düğmesinin geri sayımı.
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() {});
      if (!DateTime.now().isBefore(_challenge!.resendAvailableAt)) t.cancel();
    });
  }

  Future<void> _reset() async {
    final challenge = _challenge!;
    final code = challenge.delivery == CodeDelivery.emailLink
        ? _link.text
        : _code;
    if (code.trim().isEmpty) {
      setState(
        () => _error = challenge.delivery == CodeDelivery.emailLink
            ? 'E-postadaki bağlantıyı yapıştırın.'
            : 'Size gönderilen 6 haneli kodu girin.',
      );
      return;
    }
    if (_password.text != _repeat.text) {
      setState(() => _error = 'Şifreler aynı değil.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await _auth.attempt(
      (repo) => repo.resetPassword(challenge, code, _password.text),
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
    });
    if (error != null) return;

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
          size: 48,
        ),
        title: const Text('Şifreniz değiştirildi'),
        content: const Text('Yeni şifrenizle giriş yapabilirsiniz.'),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Giriş yap'),
          ),
        ],
      ),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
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
            Text('Şifremi unuttum', style: text.displaySmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              challenge == null
                  ? 'Hesabınızı doğrulamak için bir kod göndereceğiz.'
                  : 'Kodu girin ve yeni şifrenizi belirleyin.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (challenge == null)
              ..._requestStep()
            else
              ..._verifyStep(challenge),
            ErrorText(_error),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: challenge == null ? 'Kod gönder' : 'Şifreyi değiştir',
              loading: _loading,
              onPressed: challenge == null ? _send : _reset,
            ),
            if (challenge != null) ...[
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => setState(() {
                  _challenge = null;
                  _error = null;
                }),
                child: const Text('Başka bir yöntem dene'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _requestStep() {
    final email = _channel == CodeChannel.email;
    return [
      SegmentedButton<CodeChannel>(
        segments: const [
          ButtonSegment(
            value: CodeChannel.email,
            icon: Icon(Icons.mail_outline_rounded),
            label: Text('E-posta'),
          ),
          ButtonSegment(
            value: CodeChannel.phone,
            icon: Icon(Icons.sms_outlined),
            label: Text('Telefon'),
          ),
        ],
        selected: {_channel},
        onSelectionChanged: (v) => setState(() {
          _channel = v.first;
          _destination.clear();
          _error = null;
        }),
      ),
      const SizedBox(height: AppSpacing.lg),
      TextField(
        key: ValueKey(_channel),
        controller: _destination,
        keyboardType: email ? TextInputType.emailAddress : TextInputType.phone,
        autofillHints: [
          email ? AutofillHints.email : AutofillHints.telephoneNumber,
        ],
        decoration: InputDecoration(
          labelText: email ? 'E-posta adresiniz' : 'Cep telefonunuz',
          hintText: email ? 'ornek@mail.com' : '0555 123 45 67',
          helperText: email
              ? 'Hesabınızın e-posta adresi'
              : 'Ayarlar → Bilgilerimi güncelle\'de doğruladığınız numara',
          prefixIcon: Icon(
            email ? Icons.mail_outline_rounded : Icons.phone_iphone_rounded,
          ),
        ),
        onSubmitted: (_) => _send(),
      ),
    ];
  }

  List<Widget> _verifyStep(CodeChallenge challenge) {
    final text = Theme.of(context).textTheme;
    final wait = challenge.resendAvailableAt.difference(DateTime.now());
    final canResend = wait <= Duration.zero;

    return [
      AppCard(
        color: AppColors.primarySoft,
        borderColor: AppColors.primarySoft,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              challenge.channel == CodeChannel.email
                  ? Icons.mark_email_read_outlined
                  : Icons.sms_outlined,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: Text(
                challenge.delivery == CodeDelivery.emailLink
                    ? '${challenge.maskedDestination} adresine bir sıfırlama '
                          'e-postası gönderdik. E-postadaki bağlantıya uzun basıp '
                          'kopyalayın ve aşağıya yapıştırın.'
                    : 'Kayıtlıysa ${challenge.maskedDestination} adresine 6 haneli '
                          'bir kod gönderdik. Kod 10 dakika geçerlidir.',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      if (challenge.delivery == CodeDelivery.emailLink)
        TextField(
          controller: _link,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: 'E-postadaki bağlantı',
            prefixIcon: const Icon(Icons.link_rounded),
            suffixIcon: IconButton(
              tooltip: 'Yapıştır',
              icon: const Icon(Icons.content_paste_rounded),
              onPressed: () async {
                final data = await Clipboard.getData(Clipboard.kTextPlain);
                if (data?.text != null) _link.text = data!.text!;
              },
            ),
          ),
        )
      else
        CodeInput(onChanged: (v) => _code = v),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: canResend && !_loading ? _send : null,
          child: Text(
            canResend
                ? 'Kodu tekrar gönder'
                : 'Tekrar gönder (${TimeFormat.clock(wait + const Duration(seconds: 1))})',
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      PasswordField(
        controller: _password,
        label: 'Yeni şifre',
        newPassword: true,
        helper: 'En az 8 karakter; en az bir harf ve bir rakam',
      ),
      const SizedBox(height: AppSpacing.md),
      PasswordField(
        controller: _repeat,
        label: 'Yeni şifre (tekrar)',
        newPassword: true,
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(
        'Güvenliğiniz için kodu kimseyle paylaşmayın; biz hiçbir zaman kodunuzu sormayız.',
        style: text.bodySmall?.copyWith(color: AppColors.textSecondary),
      ),
    ];
  }
}
