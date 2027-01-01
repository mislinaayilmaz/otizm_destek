import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/credential_rules.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'profile_forms.dart';

/// Ayarlar → Bilgilerimi güncelle: ad, e-posta, telefon, şifre.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> with FormSubmit {
  late final _name = TextEditingController(
    text: ref.read(authControllerProvider)?.name ?? '',
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _toast(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _saveName() async {
    final saved = await submit(
      () => ref
          .read(authControllerProvider.notifier)
          .attempt((repo) => repo.updateName(_name.text)),
    );
    if (mounted) _toast(saved ? 'Adınız güncellendi.' : error!);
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
                  inputFormatters: Typing.name,
                  decoration: const InputDecoration(
                    labelText: 'Ad soyad',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ValueListenableBuilder(
                  valueListenable: _name,
                  builder: (_, value, _) {
                    final name = value.text.trim();
                    final changed = name.isNotEmpty && name != parent?.name;
                    return PrimaryButton(
                      label: 'Kaydet',
                      loading: loading,
                      onPressed: changed ? _saveName : null,
                    );
                  },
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
                  onTap: () => _sheet(EmailForm(onDone: _toast)),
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
                  onTap: () => _sheet(PhoneForm(onDone: _toast)),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('Şifre'),
                  subtitle: const Text('••••••••'),
                  trailing: const Text('Değiştir'),
                  onTap: () => _sheet(PasswordForm(onDone: _toast)),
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
