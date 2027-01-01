import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/address_provider.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/l10n/app_strings.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/parent/widgets/child_presence.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Çocuğun haritadaki yeri, adresi ve yol tarifi.
class LocationCard extends ConsumerWidget {
  const LocationCard({super.key, required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    final status = ref.watch(childStatusProvider(child.id)).value;

    if (status == null || !status.hasLocation) {
      return AppCard(
        child: EmptyState(
          emoji: '📍',
          message: strings.routeNoChild(child.name),
          detail: 'Çocuk modu açıkken konum birkaç dakikada bir güncellenir.',
        ),
      );
    }

    final at = (lat: status.latitude!, lng: status.longitude!);
    final accuracy = status.locationAccuracyM;
    final updatedAt = status.locationUpdatedAt;
    final address = ref.watch(addressProvider(roundedForAddress(at))).value;
    final where =
        address ?? '${at.lat.toStringAsFixed(5)}, ${at.lng.toStringAsFixed(5)}';
    void openMap() => context.push(Routes.childDirections(child.id));

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 260,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppMap(
                  interactive: false,
                  child: MapChild(
                    at: at,
                    name: child.name,
                    emoji: child.avatar,
                    accuracyM: accuracy,
                  ),
                  places: child.places,
                  fit: Geo.corners(at, 250),
                  fitKey: '$at',
                ),
                Semantics(
                  button: true,
                  label: strings.mapEnlarge,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: openMap,
                  ),
                ),
              ],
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
                Row(
                  children: [
                    Expanded(child: Text(where, style: text.titleMedium)),
                    CopyButton(text: where, tooltip: strings.copyAddress),
                  ],
                ),
                if (updatedAt != null)
                  Text(
                    'Güncellendi: ${TimeFormat.ago(updatedAt)} '
                    '(${TimeFormat.hourMinute(updatedAt)})'
                    '${accuracy == null ? '' : ' · ± ${accuracy.round()} m'}',
                    style: text.bodyMedium,
                  ),
                if (_whereabouts(strings, at) case final inPlace?) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(inPlace, style: text.bodyMedium),
                ],
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: strings.routeTitle,
                  icon: Icons.directions_rounded,
                  onPressed: openMap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// "Ev bölgesinde" ya da dışarıda olduğu; hiç yer kayıtlı değilse `null`.
  String? _whereabouts(AppStrings strings, GeoPoint at) {
    if (child.places.isEmpty) return null;
    bool isIn(SavedPlace place) => place.contains(at.lat, at.lng);
    final here = child.places.where(isIn);
    if (here.isNotEmpty) {
      return strings.atPlace(here.map((place) => place.name).join(', '));
    }
    return child.places.any((place) => place.lockOutside)
        ? strings.outsideLocked
        : strings.outsidePlaces;
  }
}
