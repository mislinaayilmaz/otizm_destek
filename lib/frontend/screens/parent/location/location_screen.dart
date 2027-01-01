import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'package:otizm_destek/frontend/screens/parent/widgets/parent_tab_header.dart';

import 'location_card.dart';
import 'location_sharing.dart';
import 'movements_card.dart';
import 'places_card.dart';

/// Seçili çocuğun yeri, kayıtlı yerler ve son hareketler.
class LocationScreen extends ConsumerWidget {
  const LocationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(selectedChildProvider);
    final status = child == null
        ? null
        : ref.watch(childStatusProvider(child.id)).value;
    final sharing = LocationSharing.of(status, context.strings);
    final sharingSection = [
      SectionHeader(context.strings.locationSharing),
      _SharingCard(sharing),
    ];

    return SafeArea(
      child: ListView(
        padding: AppSpacing.page,
        children: [
          ParentTabHeader(context.strings.location),
          const SizedBox(height: AppSpacing.lg),
          if (child == null)
            EmptyState(emoji: '📍', message: context.strings.addChildFirst)
          else ...[
            LocationCard(child: child),
            if (sharing.needsAction) ...sharingSection,
            SectionHeader(context.strings.placesTitle),
            PlacesCard(child: child),
            SectionHeader(context.strings.movesTitle),
            MovementsCard(childId: child.id),
            if (!sharing.needsAction) ...sharingSection,
          ],
        ],
      ),
    );
  }
}

/// Çocuk cihazının konum izni: konum gelmiyorsa nedeni ve ne yapılacağı.
class _SharingCard extends StatelessWidget {
  const _SharingCard(this.sharing);

  final LocationSharing sharing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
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
