import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/logic/alert_location.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Çocuğun açık çağrılarının hepsini [status] yapar. Çocuk cevap gelmeyince
/// Yardım'a yeniden basmış olabilir; ebeveynin tek cevabı hepsine yeter.
void _answerCalls(WidgetRef ref, String childId, AlertStatus status) {
  final open = ref.read(openAlertsProvider(childId)).value ?? const [];
  final calls = ref.read(communicationRepositoryProvider);
  for (final alert in open) {
    if (alert.status != status) {
      calls.updateAlertStatus(childId, alert.id, status);
    }
  }
}

/// Çocuk "Yardım"a bastığında ebeveynin ekranında açılan büyük uyarı.
Future<void> showEmergencyDialog(
  BuildContext context, {
  required ChildProfile child,
  required EmergencyAlert alert,
}) => showDialog<void>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _EmergencyDialog(child: child, alert: alert),
);

class _EmergencyDialog extends ConsumerStatefulWidget {
  const _EmergencyDialog({required this.child, required this.alert});

  final ChildProfile child;
  final EmergencyAlert alert;

  @override
  ConsumerState<_EmergencyDialog> createState() => _EmergencyDialogState();
}

class _EmergencyDialogState extends ConsumerState<_EmergencyDialog> {
  bool _closed = false;

  ChildProfile get _child => widget.child;
  EmergencyAlert get _alert => widget.alert;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      alertProvider((childId: _child.id, alertId: _alert.id)),
      (_, next) => next.whenData(_onUpdate),
    );
  }

  /// Çocuk iptal edince veya çağrı cevaplanınca (bu telefondan ya da
  /// başkasından) uyarı kendiliğinden kapanır.
  void _onUpdate(EmergencyAlert? alert) {
    if (alert == null) return;
    final cancelled = alert.status == AlertStatus.cancelled;
    final answered = _alert.isActive && !alert.isActive;
    if (cancelled || answered) _close();
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    closeDialog(context);
  }

  void _acknowledge() {
    _answerCalls(ref, _child.id, AlertStatus.acknowledged);
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(childStatusProvider(_child.id)).value;
    final place = alertLocation(_alert, status);
    return AlertDialog(
      icon: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.dangerSoft,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.sos_rounded, color: AppColors.danger, size: 40),
      ),
      title: Text(context.strings.asksForHelp(_child.name)),
      content: Text(
        '${TimeFormat.hourMinute(_alert.createdAt)} · '
        '${context.strings.ago(_alert.createdAt)}\n'
        '${place == null ? context.strings.helpNoLocation : context.strings.helpLocationAt(context.strings.ago(place.at))}\n'
        '${context.strings.helpTellChild}',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: _acknowledge,
          icon: const Icon(Icons.directions_run_rounded),
          label: Text(context.strings.helpOnMyWay),
        ),
        if (place != null) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () =>
                GoRouter.of(context).push(Routes.childDirections(_child.id)),
            icon: const Icon(Icons.directions_rounded),
            label: Text(context.strings.routeTitle),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        OutlinedButton.icon(
          onPressed: () {
            ref.read(selectedChildIdProvider.notifier).select(_child.id);
            final router = GoRouter.of(context);
            _acknowledge();
            router.go(Routes.parentWalkie);
          },
          icon: const Icon(Icons.mic_none_rounded),
          label: Text(context.strings.talkByWalkie),
        ),
      ],
    );
  }
}

/// Ana sayfanın en üstünde, açık bir yardım çağrısı varken görünen kart.
class EmergencyBanner extends ConsumerWidget {
  const EmergencyBanner({super.key, required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(openAlertsProvider(child.id)).value ?? const [];
    if (alerts.isEmpty) return const SizedBox.shrink();
    final alert = alerts.first;
    final active = alert.isActive;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        color: active ? AppColors.dangerSoft : AppColors.warningSoft,
        borderColor: active ? AppColors.danger : AppColors.warning,
        onTap: () => showEmergencyDialog(context, child: child, alert: alert),
        child: Row(
          children: [
            Icon(
              active ? Icons.sos_rounded : Icons.directions_run_rounded,
              color: active ? AppColors.danger : AppColors.warning,
              size: 32,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    active
                        ? context.strings.asksForHelp(child.name)
                        : context.strings.onYourWay(child.name),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    active
                        ? context.strings.alertTapHint(
                            context.strings.ago(alert.createdAt),
                          )
                        : context.strings.closeCallHint,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (!active)
              TextButton(
                onPressed: () =>
                    _answerCalls(ref, child.id, AlertStatus.cancelled),
                child: Text(context.strings.close),
              ),
          ],
        ),
      ),
    );
  }
}
