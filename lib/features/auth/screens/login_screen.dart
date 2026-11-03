import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/app_config.dart';
import '../../../app/routes.dart';
import '../../../data/mock/mock_database.dart';
import '../../../data/models/device_mode.dart';
import '../../mode_select/controllers/device_mode_controller.dart';
import '../controllers/auth_controller.dart';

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
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _loading ? null : _submit,
            child: _loading
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Giriş yap'),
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
