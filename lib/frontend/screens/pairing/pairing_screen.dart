import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/config/app_config.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';
import 'package:otizm_destek/backend/utils/app_exception.dart';

import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Çocuğun cihazını ebeveyn hesabındaki bir çocuk profiline bağlar.
/// Bu ekranı çocuk değil ebeveyn kullanır; bu yüzden ebeveyn temasındadır.
class PairingScreen extends ConsumerStatefulWidget {
  const PairingScreen({super.key});

  @override
  ConsumerState<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends ConsumerState<PairingScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    String? error;
    try {
      final ok = await ref
          .read(pairedChildIdProvider.notifier)
          .pair(_code.text);
      if (!ok) {
        error = 'Kod bulunamadı. Ebeveyn uygulamasındaki kodu kontrol edin.';
      }
    } on AppException catch (e) {
      error = e.message;
    }
    // Başarılıysa router çocuk ana ekranına geçer.
    if (mounted && error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cihazı Eşleştir'),
        leading: BackButton(
          onPressed: () =>
              ref.read(deviceModeProvider.notifier).select(DeviceMode.unset),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'Ebeveyn telefonunda çocuğun profilini açın ve orada görünen '
            '${AppConfig.pairingCodeLength} haneli kodu girin.',
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: AppConfig.pairingCodeLength,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, letterSpacing: 12),
            decoration: InputDecoration(errorText: _error, counterText: ''),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Eşleştir',
            loading: _loading,
            onPressed: _submit,
          ),
          if (!AppConfig.usesFirebase) ...[
            const SizedBox(height: 24),
            const Text(
              'Demo kodu: ${MockDatabase.demoPairingCode}',
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
