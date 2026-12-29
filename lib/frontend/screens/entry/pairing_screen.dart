import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/config/app_config.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';
import 'package:otizm_destek/backend/utils/app_exception.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Çocuğun telefonunu bir çocuk profiline bağlar: kod girilir, sonra ebeveyn
/// kendi telefonundan onaylar. Bu ekranı çocuk değil ebeveyn kullanır; bu
/// yüzden ebeveyn temasındadır.
class PairingScreen extends ConsumerStatefulWidget {
  const PairingScreen({super.key});

  @override
  ConsumerState<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends ConsumerState<PairingScreen> {
  final _code = TextEditingController();
  StreamSubscription<PairingState>? _answer;

  /// Ebeveynin onayını bekleyen istek; yoksa kod girilir.
  PairingRequest? _request;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _answer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final children = ref.read(childRepositoryProvider);
    try {
      final request = await children.requestPairing(_code.text);
      if (!mounted) return;
      if (request == null) {
        _backToCode(
          'Kod yanlış veya süresi dolmuş. Ebeveyn telefonundan yeni kod alın.',
        );
        return;
      }
      setState(() => _request = request);
      _answer = children
          .watchPairing(request.childId)
          .listen(
            (state) => _onAnswer(request.childId, state),
            onError: (_) => _backToCode(
              'Bağlantı kurulamadı. İnterneti kontrol edip tekrar deneyin.',
            ),
          );
    } on AppException catch (e) {
      if (mounted) _backToCode(e.message);
    }
  }

  void _onAnswer(String childId, PairingState state) {
    switch (state) {
      case PairingState.waiting:
        break;
      case PairingState.approved:
        _answer?.cancel();
        // Router çocuk kurulumuna geçer.
        ref.read(pairedChildIdProvider.notifier).completePairing(childId);
      case PairingState.removed:
        _backToCode(
          'Bağlantı onaylanmadı. Yeni kodla tekrar deneyebilirsiniz.',
        );
    }
  }

  void _backToCode([String? error]) {
    _answer?.cancel();
    _code.clear();
    setState(() {
      _request = null;
      _loading = false;
      _error = error;
    });
  }

  void _cancel(PairingRequest request) {
    _backToCode();
    // İnternet yoksa bağlantı gelince silinir; beklenmez.
    ref
        .read(childRepositoryProvider)
        .removeDevice(request.childId)
        .catchError((Object e) => debugPrint('İstek geri alınamadı: $e'));
  }

  @override
  Widget build(BuildContext context) {
    final request = _request;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cihazı Eşleştir'),
        leading: BackButton(
          onPressed: () => request == null
              ? ref
                    .read(deviceModeProvider.notifier)
                    .select(DeviceMode.choosing)
              : _cancel(request),
        ),
      ),
      body: ListView(
        padding: AppSpacing.page,
        children: request == null ? _codeForm() : _waiting(request),
      ),
    );
  }

  List<Widget> _codeForm() => [
    const Text(
      'Ebeveyn telefonunun ana sayfasında "Cihaz eşleştir"e dokunun ve '
      'çıkan ${AppConfig.pairingCodeLength} haneli kodu buraya girin.',
    ),
    const SizedBox(height: AppSpacing.lg),
    TextField(
      controller: _code,
      keyboardType: TextInputType.number,
      maxLength: AppConfig.pairingCodeLength,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 32, letterSpacing: 12),
      decoration: InputDecoration(
        errorText: _error,
        errorMaxLines: 3,
        counterText: '',
      ),
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) => _isComplete ? _submit() : null,
    ),
    const SizedBox(height: AppSpacing.lg),
    PrimaryButton(
      label: 'Eşleştir',
      loading: _loading,
      onPressed: _isComplete ? _submit : null,
    ),
    const SizedBox(height: AppSpacing.lg),
    Text(
      context.strings.onePhoneHint,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium,
    ),
    if (!AppConfig.usesFirebase) ...[
      const SizedBox(height: AppSpacing.lg),
      const Text(
        'Demo kodu: ${MockDatabase.demoPairingCode}',
        textAlign: TextAlign.center,
      ),
    ],
  ];

  bool get _isComplete => _code.text.length == AppConfig.pairingCodeLength;

  List<Widget> _waiting(PairingRequest request) {
    final text = Theme.of(context).textTheme;
    return [
      Text(
        'Onay bekleniyor',
        textAlign: TextAlign.center,
        style: text.titleLarge,
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(
        'Ebeveyn telefonunda da bu sayı çıkacak. Aynıysa oradan onaylayın.',
        textAlign: TextAlign.center,
        style: text.bodyMedium,
      ),
      const SizedBox(height: AppSpacing.lg),
      Center(child: BigCode(request.checkNumber)),
      const SizedBox(height: AppSpacing.lg),
      OutlinedButton(
        onPressed: () => _cancel(request),
        child: const Text('Vazgeç'),
      ),
    ];
  }
}
