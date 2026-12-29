import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/services/biometric_service.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';
import 'package:otizm_destek/backend/state/parent_lock_controller.dart';
import 'package:otizm_destek/backend/state/parent_pin.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Ebeveyn alanının kilidi.
///
/// Şifreyle giriş yapıldıktan sonra da, uygulama her açıldığında da ebeveyn
/// alanına Face ID ile girilir. Face ID yoksa veya başarısız olursa PIN. Hesabın
/// bu telefonda PIN'i yoksa önce o belirlenir.
class ParentLockScreen extends ConsumerStatefulWidget {
  const ParentLockScreen({super.key});

  @override
  ConsumerState<ParentLockScreen> createState() => _ParentLockScreenState();
}

/// Kilit ekranında o an ne gösteriliyor?
enum _Step { checking, biometric, pin, confirmAccount, newPin }

class _ParentLockScreenState extends ConsumerState<ParentLockScreen> {
  _Step _step = _Step.checking;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final hasPin = await ref.read(parentPinProvider).isSet();
    if (!mounted) return;
    if (hasPin) {
      // Face ID kendiliğinden istenir; ebeveynin bir şeye dokunması gerekmez.
      await _tryBiometric();
    } else {
      final entered = ref.read(authControllerProvider.notifier).passwordEntered;
      setState(() => _step = entered ? _Step.newPin : _Step.confirmAccount);
    }
  }

  Future<void> _tryBiometric() async {
    final biometric = ref.read(biometricAuthProvider);
    final enabled = ref.read(localStorageProvider).biometricEnabled;
    final available = enabled && await biometric.isAvailable();
    if (!mounted) return;
    setState(() {
      _biometricAvailable = available;
      _step = available ? _Step.biometric : _Step.pin;
    });
    if (!available) return;

    final ok = await biometric.authenticate(
      'Ebeveyn alanını açmak için kimliğinizi doğrulayın',
    );
    if (!mounted) return;
    if (ok) {
      _unlock();
    } else {
      setState(() => _step = _Step.pin);
    }
  }

  void _unlock() => ref.read(parentUnlockedProvider.notifier).unlock();

  void _askNewPin() => setState(() => _step = _Step.newPin);

  List<Widget> _content() => switch (_step) {
    _Step.checking => const [CircularProgressIndicator()],
    _Step.biometric => [
      PrimaryButton(
        label: 'Face ID ile aç',
        icon: Icons.face_rounded,
        onPressed: _tryBiometric,
      ),
      const SizedBox(height: AppSpacing.sm),
      TextButton(
        onPressed: () => setState(() => _step = _Step.pin),
        child: const Text('PIN ile gir'),
      ),
    ],
    _Step.pin => [
      PinEntry(onCorrect: _unlock, onForgot: _askNewPin),
      if (_biometricAvailable)
        TextButton.icon(
          onPressed: _tryBiometric,
          icon: const Icon(Icons.face_rounded),
          label: const Text('Face ID ile dene'),
        ),
    ],
    _Step.confirmAccount => [
      const Text(
        'Bu telefonda henüz PIN\'iniz yok. Belirlemek için önce hesap '
        'şifrenizi girin.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: AppSpacing.md),
      PrimaryButton(
        label: 'Hesap şifremi gir',
        icon: Icons.password_rounded,
        onPressed: () async {
          if (await confirmAccount(context) && mounted) _askNewPin();
        },
      ),
    ],
    _Step.newPin => [NewPinEntry(onSaved: _unlock)],
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final parent = ref.watch(authControllerProvider);

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            // Geri: "Bu cihazı kim kullanacak?" ekranına döner.
            Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: IconButton(
                  tooltip: 'Geri',
                  onPressed: () => ref
                      .read(deviceModeProvider.notifier)
                      .select(DeviceMode.unset),
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                ),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: AppSpacing.page,
                child: Column(
                  children: [
                    Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        color: AppColors.primarySoft,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.face_unlock_rounded,
                        size: 44,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Ebeveyn alanı', style: text.headlineSmall),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      parent == null
                          ? 'Devam etmek için kimliğinizi doğrulayın'
                          : '${parent.email} · Devam etmek için kimliğinizi doğrulayın',
                      textAlign: TextAlign.center,
                      style: text.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    ..._content(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
