import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../data/mock/mock_database.dart';
import '../../../data/models/device_mode.dart';
import '../../mode_select/controllers/device_mode_controller.dart';
import '../controllers/pairing_controller.dart';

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
    final ok = await ref.read(pairedChildIdProvider.notifier).pair(_code.text);
    // Başarılıysa router çocuk ana ekranına geçer.
    if (mounted && !ok) {
      setState(() {
        _loading = false;
        _error = 'Kod bulunamadı. Ebeveyn uygulamasındaki kodu kontrol edin.';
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
            '${AppConstants.pairingCodeLength} haneli kodu girin.',
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            maxLength: AppConstants.pairingCodeLength,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 32, letterSpacing: 12),
            decoration: InputDecoration(errorText: _error, counterText: ''),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _loading ? null : _submit,
            child: const Text('Eşleştir'),
          ),
          const SizedBox(height: 24),
          const Text(
            'Demo kodu: ${MockDatabase.demoPairingCode}',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
