import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/time_format.dart';
import '../../../data/data_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/empty_state.dart';

/// Çocuk cihazının son bildirdiği konum.
///
/// TODO(konum): google_maps_flutter ile harita, güvenli bölge (geofence) çizimi.
class LocationScreen extends ConsumerWidget {
  const LocationScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(childStatusProvider(childId));
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Konum')),
      body: AsyncValueView(
        value: status,
        data: (s) {
          if (!s.hasLocation) {
            return const EmptyState(
              emoji: '📍',
              message: 'Çocuğun cihazından henüz konum gelmedi.',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Harita gelene kadar yer tutucu.
              Container(
                height: 240,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.map_outlined, size: 48),
                    SizedBox(height: 8),
                    Text('Harita burada gösterilecek'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.my_location),
                title: Text(
                  '${s.latitude!.toStringAsFixed(5)}, '
                  '${s.longitude!.toStringAsFixed(5)}',
                ),
                subtitle: Text(
                  'Güncellendi: ${TimeFormat.ago(s.locationUpdatedAt!)} '
                  '(${TimeFormat.hourMinute(s.locationUpdatedAt!)})',
                ),
              ),
              const ListTile(
                leading: Icon(Icons.shield_outlined),
                title: Text('Güvenli bölgeler'),
                subtitle: Text('Ev ve okul gibi alanlar — Faz 2'),
                enabled: false,
              ),
            ],
          );
        },
      ),
    );
  }
}
