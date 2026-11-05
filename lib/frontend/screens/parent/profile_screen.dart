import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/credential_rules.dart';
import 'package:otizm_destek/backend/models/verification.dart';
import 'package:otizm_destek/backend/repositories/auth_repository.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Ayarlar → Bilgilerimi güncelle: ad, e-posta, telefon, şifre.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final _name = TextEditingController(
    text: ref.read(authControllerProvider)?.name ?? '',
  );
  bool _savingName = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _toast(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _saveName() async {
    setState(() => _savingName = true);
    final error = await ref
        .read(authControllerProvider.notifier)
        .attempt((repo) => repo.updateName(_name.text));
    if (!mounted) return;
    setState(() => _savingName = false);
    _toast(error ?? 'Adınız güncellendi.');
  }

  Future<void> _sheet(Widget child) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(padding: AppSpacing.page, child: child),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final parent = ref.watch(authControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Bilgilerimi güncelle')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        children: [
          const SectionHeader('Ad soyad'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Ad soyad',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'Kaydet',
                  loading: _savingName,
                  onPressed: _saveName,
                ),
              ],
            ),
          ),
          const SectionHeader('Giriş bilgileri'),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.mail_outline_rounded),
                  title: const Text('E-posta'),
                  subtitle: Text(parent?.email ?? ''),
                  trailing: const Text('Değiştir'),
                  onTap: () => _sheet(_EmailForm(onDone: _toast)),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.phone_iphone_rounded),
                  title: const Text('Telefon'),
                  subtitle: Text(
                    parent?.phone == null
                        ? 'Eklenmedi · şifremi unuttum için ekleyin'
                        : '${CredentialRules.formatTrPhone(parent!.phone!)} · doğrulandı',
                  ),
                  trailing: Text(parent?.phone == null ? 'Ekle' : 'Değiştir'),
                  onTap: () => _sheet(_PhoneForm(onDone: _toast)),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('Şifre'),
                  subtitle: const Text('••••••••'),
                  trailing: const Text('Değiştir'),
                  onTap: () => _sheet(_PasswordForm(onDone: _toast)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'E-posta ve şifre değişikliklerinde güvenliğiniz için mevcut şifreniz '
            'sorulur. Telefon numarası SMS koduyla doğrulanmadan eklenmez.',
            style: text.bodyMedium,
          ),
        ],
      ),
    );
  }
}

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

class _EmailForm extends ConsumerStatefulWidget {
  const _EmailForm({required this.onDone});

  final ValueChanged<String> onDone;

  @override
  ConsumerState<_EmailForm> createState() => _EmailFormState();
}

class _EmailFormState extends ConsumerState<_EmailForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    EmailChange? result;
    final error = await ref.read(authControllerProvider.notifier).attempt((
      repo,
    ) async {
      result = await repo.changeEmail(
        newEmail: _email.text,
        currentPassword: _password.text,
      );
    });
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop();
    widget.onDone(
      result == EmailChange.pendingVerification
          ? 'Yeni adrese onay bağlantısı gönderdik; onaylayınca e-postanız değişir.'
          : 'E-postanız güncellendi.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return _FormSheet(
      title: 'E-postayı değiştir',
      children: [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(
            labelText: 'Yeni e-posta',
            prefixIcon: Icon(Icons.mail_outline_rounded),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PasswordField(controller: _password, label: 'Mevcut şifre'),
        ErrorText(_error),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Kaydet', loading: _loading, onPressed: _submit),
      ],
    );
  }
}

class _PhoneForm extends ConsumerStatefulWidget {
  const _PhoneForm({required this.onDone});

  final ValueChanged<String> onDone;

  @override
  ConsumerState<_PhoneForm> createState() => _PhoneFormState();
}

class _PhoneFormState extends ConsumerState<_PhoneForm> {
  final _phone = TextEditingController();
  CodeChallenge? _challenge;
  String _code = '';
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    CodeChallenge? challenge;
    final error = await ref.read(authControllerProvider.notifier).attempt((
      repo,
    ) async {
      challenge = await repo.sendPhoneCode(_phone.text);
    });
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = error;
      _challenge = challenge ?? _challenge;
    });
  }

  Future<void> _confirm() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await ref
        .read(authControllerProvider.notifier)
        .attempt((repo) => repo.confirmPhone(_challenge!, _code));
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop();
    widget.onDone('Telefon numaranız doğrulandı ve eklendi.');
  }

  @override
  Widget build(BuildContext context) {
    final challenge = _challenge;
    return _FormSheet(
      title: challenge == null ? 'Telefon numarası' : 'SMS kodunu girin',
      children: [
        if (challenge == null)
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            decoration: const InputDecoration(
              labelText: 'Cep telefonu',
              hintText: '0555 123 45 67',
              prefixIcon: Icon(Icons.phone_iphone_rounded),
            ),
          )
        else ...[
          Text(
            '${challenge.maskedDestination} numarasına gönderilen 6 haneli kodu girin.',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          CodeInput(onChanged: (v) => _code = v),
        ],
        ErrorText(_error),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: challenge == null ? 'Kod gönder' : 'Doğrula',
          loading: _loading,
          onPressed: challenge == null ? _send : _confirm,
        ),
      ],
    );
  }
}

class _PasswordForm extends ConsumerStatefulWidget {
  const _PasswordForm({required this.onDone});

  final ValueChanged<String> onDone;

  @override
  ConsumerState<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends ConsumerState<_PasswordForm> {
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _repeat = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_next.text != _repeat.text) {
      setState(() => _error = 'Yeni şifreler aynı değil.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await ref
        .read(authControllerProvider.notifier)
        .attempt(
          (repo) => repo.changePassword(
            currentPassword: _current.text,
            newPassword: _next.text,
          ),
        );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop();
    widget.onDone('Şifreniz değiştirildi.');
  }

  @override
  Widget build(BuildContext context) {
    return _FormSheet(
      title: 'Şifreyi değiştir',
      children: [
        PasswordField(controller: _current, label: 'Mevcut şifre'),
        const SizedBox(height: AppSpacing.md),
        PasswordField(
          controller: _next,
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
        ErrorText(_error),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Şifreyi değiştir',
          loading: _loading,
          onPressed: _submit,
        ),
      ],
    );
  }
}
