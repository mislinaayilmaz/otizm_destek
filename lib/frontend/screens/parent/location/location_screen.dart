import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/maps.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'location_sharing.dart';

import 'package:otizm_destek/frontend/screens/parent/widgets/child_presence.dart';
import 'package:otizm_destek/frontend/screens/parent/widgets/parent_tab_header.dart';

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
          message: '${child.name} için konum henüz gelmedi',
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
    final sharing = LocationSharing.of(status);
    final detail = sharing.detail;

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: sharing.background,
              shape: BoxShape.circle,
            ),
            child: Icon(sharing.icon, color: sharing.color, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sharing.title, style: text.titleMedium),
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
