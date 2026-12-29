import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Apple Haritalar'da bir konumu açar (API anahtarı gerektirmez).
Future<void> openInMaps(double latitude, double longitude, String label) =>
    launchUrl(
      Uri.https('maps.apple.com', '/', {
        'll': '$latitude,$longitude',
        'q': label,
      }),
      mode: LaunchMode.externalApplication,
    );

/// Apple Haritalar'da bulunduğunuz yerden bir konuma yol tarifi açar.
Future<void> openDirections(double latitude, double longitude) => launchUrl(
  Uri.https('maps.apple.com', '/', {'daddr': '$latitude,$longitude'}),
  mode: LaunchMode.externalApplication,
);

/// Yardım çağrısında gösterilecek konum: çağrıya eklenen konum ile çocuk
/// cihazının sonradan gönderdiği anlık konumdan daha yeni olanı.
///
/// Çağrı konum ölçümünü beklemeden gider; taze ölçüm birkaç saniye sonra
/// anlık duruma yazılır.
({double latitude, double longitude, DateTime at})? alertLocation(
  EmergencyAlert alert,
  ChildStatus? status,
) {
  final fromAlert = alert.hasLocation
      ? (
          latitude: alert.latitude!,
          longitude: alert.longitude!,
          at: alert.createdAt,
        )
      : null;
  final statusAt = status?.locationUpdatedAt;
  final fromStatus = status != null && status.hasLocation && statusAt != null
      ? (latitude: status.latitude!, longitude: status.longitude!, at: statusAt)
      : null;
  if (fromAlert == null) return fromStatus;
  if (fromStatus == null) return fromAlert;
  return fromStatus.at.isAfter(fromAlert.at) ? fromStatus : fromAlert;
}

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
    // Üstte başka bir pencere açık olabilir; yalnızca bu uyarı kapanır.
    final route = ModalRoute.of(context);
    if (route != null) Navigator.of(context).removeRoute(route);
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
      title: Text('${_child.name} yardım istiyor'),
      content: Text(
        '${TimeFormat.hourMinute(_alert.createdAt)} · '
        '${TimeFormat.ago(_alert.createdAt)}\n'
        '${place == null ? 'Konum henüz gelmedi.' : 'Konum: ${TimeFormat.ago(place.at)}'}\n'
        'Çocuğunuza gördüğünüzü bildirin; ekranında "Ailen geliyor" yazacak.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      actionsOverflowDirection: VerticalDirection.down,
      actions: [
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          onPressed: _acknowledge,
          icon: const Icon(Icons.directions_run_rounded),
          label: const Text('Gördüm, geliyorum'),
        ),
        if (place != null) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton.icon(
            onPressed: () => openDirections(place.latitude, place.longitude),
            icon: const Icon(Icons.directions_rounded),
            label: const Text('Yol tarifi'),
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
          label: const Text('Telsizle konuş'),
        ),
        if (place != null) ...[
          const SizedBox(height: AppSpacing.xs),
          TextButton.icon(
            onPressed: () =>
                openInMaps(place.latitude, place.longitude, _child.name),
            icon: const Icon(Icons.map_outlined),
            label: const Text('Haritada aç'),
          ),
        ],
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
                        ? '${child.name} yardım istiyor'
                        : '${child.name}\'e geliyorsunuz',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    active
                        ? '${TimeFormat.ago(alert.createdAt)} · Dokunun'
                        : 'Yanına ulaşınca çağrıyı kapatın',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (!active)
              TextButton(
                onPressed: () =>
                    _answerCalls(ref, child.id, AlertStatus.cancelled),
                child: const Text('Kapat'),
              ),
          ],
        ),
      ),
    );
  }
}
