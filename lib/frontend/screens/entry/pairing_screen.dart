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
    final strings = context.strings;
    final children = ref.read(childRepositoryProvider);
    try {
      final request = await children.requestPairing(_code.text);
      if (!mounted) return;
      if (request == null) {
        _backToCode(strings.pairingWrongCode);
        return;
      }
      setState(() => _request = request);
      _answer = children
          .watchPairing(request.childId)
          .listen(
            (state) => _onAnswer(request.childId, state),
            onError: (_) => _backToCode(strings.connectionFailed),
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
        _backToCode(context.strings.pairingRejected);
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
        title: Text(context.strings.pairingTitle),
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
    Text(context.strings.pairingIntro(AppConfig.pairingCodeLength)),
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
      label: context.strings.pairingButton,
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
      Text(
        context.strings.pairingDemoCode(MockDatabase.demoPairingCode),
        textAlign: TextAlign.center,
      ),
    ],
  ];

  bool get _isComplete => _code.text.length == AppConfig.pairingCodeLength;

  List<Widget> _waiting(PairingRequest request) {
    final text = Theme.of(context).textTheme;
    return [
      Text(
        context.strings.pairingWaiting,
        textAlign: TextAlign.center,
        style: text.titleLarge,
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(
        context.strings.pairingCompare,
        textAlign: TextAlign.center,
        style: text.bodyMedium,
      ),
      const SizedBox(height: AppSpacing.lg),
      Center(child: BigCode(request.checkNumber)),
      const SizedBox(height: AppSpacing.lg),
      OutlinedButton(
        onPressed: () => _cancel(request),
        child: Text(context.strings.cancel),
      ),
    ];
  }
}
