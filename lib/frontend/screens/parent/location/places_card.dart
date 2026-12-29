import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Ebeveynin kaydettiği yerler; dokununca düzenlenir.
class PlacesCard extends ConsumerWidget {
  const PlacesCard({super.key, required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    final access = ref
        .watch(childStatusProvider(child.id))
        .value
        ?.locationAccess;
    final places = child.places;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (places.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(strings.placesEmpty, style: text.bodyMedium),
            ),
          for (final place in places)
            ListTile(
              leading: Icon(
                place.lockOutside
                    ? Icons.lock_outline_rounded
                    : Icons.home_outlined,
                color: AppColors.primary,
              ),
              title: Text(place.name),
              subtitle: Text(
                [
                  strings.placeInfoRadius(place.radiusM),
                  if (place.notifyExit) strings.placeInfoExit,
                  if (place.notifyEnter) strings.placeInfoEnter,
                  if (place.lockOutside) strings.placeInfoLock,
                ].join(' · '),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () =>
                  context.push(Routes.childPlace(child.id, placeId: place.id)),
            ),
          if (places.isNotEmpty && access != null && !access.granted)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                strings.placesNeedLocation,
                style: text.bodyMedium?.copyWith(color: AppColors.danger),
              ),
            ),
          if (places.length < SavedPlace.maxCount)
            TextButton.icon(
              onPressed: () => context.push(Routes.childPlace(child.id)),
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(strings.placeAdd),
            ),
        ],
      ),
    );
  }
}
