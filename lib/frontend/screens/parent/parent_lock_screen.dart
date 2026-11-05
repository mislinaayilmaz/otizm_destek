import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/services/biometric_service.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';
import 'package:otizm_destek/backend/state/parent_lock_controller.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Ebeveyn alanının kilidi.
///
/// Şifreyle giriş yapıldıktan sonra da, uygulama her açıldığında da ebeveyn
/// alanına Face ID ile girilir. Face ID yoksa veya başarısız olursa PIN.
class ParentLockScreen extends ConsumerStatefulWidget {
  const ParentLockScreen({super.key});

  @override
  ConsumerState<ParentLockScreen> createState() => _ParentLockScreenState();
}

class _ParentLockScreenState extends ConsumerState<ParentLockScreen> {
  bool _biometricAvailable = false;
  bool _showPin = false;
  bool _checking = true;
  String? _pinError;

  @override
  void initState() {
    super.initState();
    // Ekran açılır açılmaz Face ID istenir; ebeveynin bir şeye dokunması gerekmez.
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
  }

  Future<void> _tryBiometric() async {
    final biometric = ref.read(biometricAuthProvider);
    final enabled = ref.read(localStorageProvider).biometricEnabled;
    final available = enabled && await biometric.isAvailable();
    if (!mounted) return;
    setState(() {
      _biometricAvailable = available;
      _checking = false;
      _showPin = !available;
    });
    if (!available) return;

    final ok = await biometric.authenticate(
      'Ebeveyn alanını açmak için kimliğinizi doğrulayın',
    );
    if (!mounted) return;
    if (ok) {
      ref.read(parentUnlockedProvider.notifier).unlock();
    } else {
      setState(() => _showPin = true);
    }
  }

  void _checkPin(String pin) {
    if (pin == ref.read(localStorageProvider).parentPin) {
      ref.read(parentUnlockedProvider.notifier).unlock();
    } else {
      setState(() => _pinError = 'PIN yanlış, tekrar deneyin.');
    }
  }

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
                    if (_checking)
                      const CircularProgressIndicator()
                    else if (_showPin) ...[
                      PinPad(onCompleted: _checkPin, errorText: _pinError),
                      if (_biometricAvailable) ...[
                        const SizedBox(height: AppSpacing.md),
                        TextButton.icon(
                          onPressed: _tryBiometric,
                          icon: const Icon(Icons.face_rounded),
                          label: const Text('Face ID ile dene'),
                        ),
                      ],
                    ] else ...[
                      PrimaryButton(
                        label: 'Face ID ile aç',
                        icon: Icons.face_rounded,
                        onPressed: _tryBiometric,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: () => setState(() => _showPin = true),
                        child: const Text('PIN ile gir'),
                      ),
                    ],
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
