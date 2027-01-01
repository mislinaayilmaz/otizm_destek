import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/state/auth_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with FormSubmit {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _consentGiven = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) {
      return showError('Lütfen adınızı yazın.');
    }
    final registered = await submit(
      () => ref
          .read(authControllerProvider.notifier)
          .register(_name.text, _email.text, _password.text),
    );
    if (registered && mounted) context.go(Routes.parentLock);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kayıt Ol'),
        leading: BackButton(onPressed: () => context.go(Routes.login)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            inputFormatters: Typing.name,
            decoration: const InputDecoration(labelText: 'Ad Soyad'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            inputFormatters: Typing.email,
            decoration: const InputDecoration(labelText: 'E-posta'),
          ),
          const SizedBox(height: 16),
          PasswordField(
            controller: _password,
            newPassword: true,
            helper: 'En az 8 karakter; en az bir harf ve bir rakam',
          ),
          const SizedBox(height: 8),
          // KVKK: çocuk verisi işlendiği için açık rıza zorunlu.
          CheckboxListTile(
            value: _consentGiven,
            onChanged: (value) =>
                setState(() => _consentGiven = value ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'Aydınlatma metnini okudum; çocuğumun verilerinin ve konumunun '
              'işlenmesine onay veriyorum.',
            ),
          ),
          ErrorText(error),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Hesap oluştur',
            loading: loading,
            // KVKK onayı verilmeden hesap açılamaz.
            onPressed: _consentGiven ? _submit : null,
          ),
        ],
      ),
    );
  }
}
