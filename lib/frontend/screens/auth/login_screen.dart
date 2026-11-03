import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/config/app_config.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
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
    final error = await ref
        .read(authControllerProvider.notifier)
        .signIn(_email.text, _password.text);
    // Başarılı girişte router ebeveyn ana sayfasına yönlendirir.
    if (mounted) {
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ebeveyn Girişi')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: 'E-posta'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _password,
            obscureText: true,
            autofillHints: const [AutofillHints.password],
            decoration: const InputDecoration(labelText: 'Şifre'),
            onSubmitted: (_) => _submit(),
          ),
          ErrorText(_error),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Giriş yap',
            loading: _loading,
            onPressed: _submit,
          ),
          TextButton(
            onPressed: () => context.go(Routes.register),
            child: const Text('Hesabınız yok mu? Kayıt olun'),
          ),
          const SizedBox(height: 24),
          if (!AppConfig.usesFirebase)
            const Text(
              'Demo hesabı: ${MockDatabase.demoEmail} / ${MockDatabase.demoPassword}',
              textAlign: TextAlign.center,
            ),
          TextButton(
            onPressed: () =>
                ref.read(deviceModeProvider.notifier).select(DeviceMode.unset),
            child: const Text('Cihaz türünü değiştir'),
          ),
        ],
      ),
    );
  }
}
