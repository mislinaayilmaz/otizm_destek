import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'widgets/child_status_line.dart';
import 'widgets/parent_tab_header.dart';
import 'widgets/emergency.dart';

/// Seçili çocuğun son bildirdiği konum.
///
/// TODO(konum): Uygulama içi harita (MapKit) ve güvenli bölgeler (geofence).
class LocationScreen extends ConsumerWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(selectedChildProvider);
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: ListView(
        padding: AppSpacing.page,
        children: [
          const ParentTabHeader('Konum'),
          const SizedBox(height: AppSpacing.lg),
          if (child == null)
            const EmptyState(emoji: '📍', message: 'Önce bir çocuk ekleyin.')
          else ...[
            _LocationCard(child: child),
            const SectionHeader('Konum paylaşımı'),
            _SharingCard(child: child),
          ],
          const SectionHeader('Güvenli bölgeler'),
          AppCard(
            child: Row(
              children: [
                const Icon(
                  Icons.shield_outlined,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    'Ev ve okul gibi alanlardan çıkınca bildirim — yakında.',
                    style: text.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationCard extends ConsumerWidget {
  const _LocationCard({required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final status = ref.watch(childStatusProvider(child.id)).value;

    if (status == null || !status.hasLocation) {
      return AppCard(
        child: EmptyState(
          emoji: '📍',
          message: '${child.name}\'in konumu henüz gelmedi',
          detail: 'Çocuk modu açıkken konum birkaç dakikada bir güncellenir.',
        ),
      );
    }

    final accuracy = status.locationAccuracyM;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Basit harita görünümü: konumun kendisi Apple Haritalar'da açılır.
          SizedBox(
            height: 200,
            child: CustomPaint(
              painter: _MapPatternPainter(),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AvatarBadge(
                      child.avatar,
                      size: 64,
                      color: Colors.white,
                      ring: AppColors.primary,
                    ),
                    const Icon(
                      Icons.arrow_drop_down_rounded,
                      color: AppColors.primary,
                      size: 36,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md + 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(child.name, style: text.titleLarge)),
                    ChildPresencePill.presencePill(status),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Güncellendi: ${TimeFormat.ago(status.locationUpdatedAt!)} '
                  '(${TimeFormat.hourMinute(status.locationUpdatedAt!)})'
                  '${accuracy == null ? '' : ' · ± ${accuracy.round()} m'}',
                  style: text.bodyMedium,
                ),
                Text(
                  '${status.latitude!.toStringAsFixed(5)}, '
                  '${status.longitude!.toStringAsFixed(5)}',
                  style: text.bodyMedium?.copyWith(fontSize: 13),
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'Haritada aç',
                  icon: Icons.map_rounded,
                  onPressed: () => openInMaps(
                    status.latitude!,
                    status.longitude!,
                    child.name,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Çocuk cihazının konum izni: konum gelmiyorsa nedeni ve ne yapılacağı.
class _SharingCard extends ConsumerWidget {
  const _SharingCard({required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final status = ref.watch(childStatusProvider(child.id)).value;
    final (icon, color, soft, title, detail) = describeLocationSharing(status);

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: text.titleMedium),
                if (detail != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(detail, style: text.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Konum izninin ebeveyne nasıl anlatılacağı: simge, renkler, başlık, açıklama.
@visibleForTesting
(IconData, Color, Color, String, String?) describeLocationSharing(
  ChildStatus? status,
) {
  const ok = (
    Icons.check_circle_rounded,
    AppColors.success,
    AppColors.successSoft,
  );
  const warn = (Icons.info_rounded, AppColors.warning, AppColors.warningSoft);
  const bad = (
    Icons.location_off_rounded,
    AppColors.danger,
    AppColors.dangerSoft,
  );

  final access = status?.locationAccess;
  if (status == null || access == null) {
    return (
      Icons.help_outline_rounded,
      AppColors.textSecondary,
      AppColors.background,
      'Bilinmiyor',
      'Çocuğun cihazında uygulama açılınca izin durumu burada görünür.',
    );
  }
  if (status.sharedPhone) {
    return (
      Icons.phone_iphone_rounded,
      AppColors.primary,
      AppColors.primarySoft,
      'Bu telefon',
      'Çocuk modu sizin telefonunuzda açılıyor; gösterilen yer bu telefonun konumu.',
    );
  }
  if (access.granted && status.locationPrecise == false) {
    return (
      warn.$1,
      warn.$2,
      warn.$3,
      'Yaklaşık konum',
      'Konum kilometreler düzeyinde. Çocuğun cihazında Ayarlar → Otizm Destek '
          '→ Konum → "Kesin Konum"u açın.',
    );
  }
  return switch (access) {
    LocationAccess.always => (ok.$1, ok.$2, ok.$3, 'Her zaman · Kesin', null),
    LocationAccess.whileInUse => (
      ok.$1,
      ok.$2,
      ok.$3,
      'Uygulama açıkken · Kesin',
      'Çocuğun ekranı kilitliyken veya uygulama kapalıyken konum gelmez.',
    ),
    LocationAccess.notAsked => (
      warn.$1,
      warn.$2,
      warn.$3,
      'İzin henüz verilmedi',
      'Çocuğun cihazında uygulamayı açın ve "Konum paylaşımı" ekranında '
          '"İzinleri ver"e dokunun.',
    ),
    LocationAccess.denied => (
      bad.$1,
      bad.$2,
      bad.$3,
      'Konum izni kapalı',
      'Çocuğun cihazında Ayarlar → Otizm Destek → Konum → '
          '"Uygulamayı Kullanırken"i seçin.',
    ),
    LocationAccess.servicesOff => (
      bad.$1,
      bad.$2,
      bad.$3,
      'Konum Servisleri kapalı',
      'Çocuğun cihazında Ayarlar → Gizlilik ve Güvenlik → Konum Servisleri\'ni açın.',
    ),
  };
}

/// Harita izlenimi veren sade sokak deseni.
class _MapPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFE8EEF7),
    );
    final park = Paint()..color = const Color(0xFFD4EBD9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.62,
          size.height * 0.08,
          size.width * 0.3,
          size.height * 0.4,
        ),
        const Radius.circular(16),
      ),
      park,
    );
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 14;
    for (final f in [0.3, 0.72]) {
      canvas.drawLine(
        Offset(0, size.height * f),
        Offset(size.width, size.height * f),
        road,
      );
    }
    for (final f in [0.22, 0.55, 0.85]) {
      canvas.drawLine(
        Offset(size.width * f, 0),
        Offset(size.width * f, size.height),
        road,
      );
    }
  }

  @override
  bool shouldRepaint(_MapPatternPainter oldDelegate) => false;
}
