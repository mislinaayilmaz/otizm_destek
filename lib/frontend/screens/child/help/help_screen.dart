import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/location_service.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Acil yardım: açıldığı anda ebeveynin telefonuna çağrı (konumla) gider.
///
/// Çocuğa sakin bir dille haber verildiği söylenir; ebeveyn "geliyorum"
/// dediğinde ekran değişir. Yanlışlıkla basıldıysa tek dokunuşla iptal edilir.
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  EmergencyAlert? _alert;

  /// Aynı durum iki kez söylenmesin (çağrı oluşturulunca ve akış ilk değeri verince).
  AlertStatus? _announced;

  @override
  void initState() {
    super.initState();
    _raise();
  }

  Future<void> _raise() async {
    final childId = ref.read(pairedChildIdProvider);
    if (childId == null) return;
    final position = await ref.read(locationServiceProvider).currentPosition();
    final alert = await ref
        .read(communicationRepositoryProvider)
        .raiseAlert(
          childId,
          latitude: position?.latitude,
          longitude: position?.longitude,
        );
    if (!mounted) return;
    setState(() => _alert = alert);
    _announce(alert.status);
  }

  /// Her durum değişikliğinde bir kez, yumuşak sesle söylenir.
  void _announce(AlertStatus status) {
    if (status == _announced) return;
    _announced = status;
    final (title, message) = _texts(status);
    ref.read(speechServiceProvider).speak('$title $message');
  }

  static (String, String) _texts(AlertStatus? status) => switch (status) {
    null => ('Ailene haber veriyorum…', 'Biraz bekle.'),
    AlertStatus.acknowledged => (
      'Ailen geliyor! 💛',
      'Mesajını gördüler ve yanına geliyorlar.',
    ),
    _ => (
      'Ailene haber verdim.',
      'Sakin ol, güvendesin. Birazdan seninle olacaklar. '
          'Beklerken yavaşça nefes alabilirsin.',
    ),
  };

  Future<void> _cancel() async {
    final alert = _alert;
    if (alert != null) {
      await ref
          .read(communicationRepositoryProvider)
          .updateAlertStatus(alert.childId, alert.id, AlertStatus.cancelled);
    }
    if (mounted) context.go(Routes.childHome);
  }

  @override
  Widget build(BuildContext context) {
    final alert = _alert;
    AlertStatus? status = alert?.status;
    if (alert != null) {
      final key = (childId: alert.childId, alertId: alert.id);
      status = ref.watch(alertProvider(key)).value?.status ?? status;
      ref.listen(alertProvider(key), (_, next) {
        final now = next.value?.status;
        if (now != null) _announce(now);
      });
    }
    final acknowledged = status == AlertStatus.acknowledged;
    final (title, message) = _texts(status);

    return Scaffold(
      backgroundColor: acknowledged
          ? AppColors.mint
          : AppColors.childBackground,
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.page,
          child: Column(
            children: [
              // Geri: ana ekrana döner; çağrı güvenlik için açık kalır
              // (iptal yalnızca "Yanlışlıkla bastım" ile).
              Align(
                alignment: Alignment.centerLeft,
                child: ChildRoundButton(
                  icon: Icons.arrow_back_rounded,
                  label: 'Geri',
                  onTap: () => context.go(Routes.childHome),
                ),
              ),
              const Spacer(),
              BulutCharacter(
                size: 200,
                face: acknowledged ? BulutFace.happy : BulutFace.calm,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const Spacer(),
              if (acknowledged)
                ChildButton(
                  label: 'Ailemle konuş',
                  icon: Icons.mic_rounded,
                  color: AppColors.rose,
                  onPressed: () =>
                      context.go(Routes.childActivity(ActivityType.walkie)),
                )
              else
                ChildButton(
                  label: 'Birlikte nefes alalım',
                  color: AppColors.aqua,
                  onPressed: () =>
                      context.go(Routes.childActivity(ActivityType.calm)),
                ),
              const SizedBox(height: AppSpacing.md),
              ChildButton(
                label: acknowledged ? 'Ana ekran' : 'Yanlışlıkla bastım',
                secondary: true,
                onPressed: acknowledged
                    ? () => context.go(Routes.childHome)
                    : _cancel,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
