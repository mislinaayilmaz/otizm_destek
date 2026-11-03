import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../data/data_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/empty_state.dart';
import '../widgets/child_status_line.dart';

/// Tek bir çocuğun özeti ve yönetim menüsü.
class ChildDetailScreen extends ConsumerWidget {
  const ChildDetailScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(childProvider(childId));
    final stars = ref.watch(childStatusProvider(childId)).value?.stars ?? 0;

    return Scaffold(
      appBar: AppBar(title: Text(child.value?.name ?? '')),
      body: AsyncValueView(
        value: child,
        data: (profile) {
          if (profile == null) {
            return const EmptyState(emoji: '🔍', message: 'Profil bulunamadı.');
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Text(
                        profile.avatar,
                        style: const TextStyle(fontSize: 56),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${profile.name}, ${profile.age} yaş',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            ChildStatusLine(childId: childId),
                            const SizedBox(height: 4),
                            Text('⭐ $stars yıldız'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Eşleştirme kodu'),
                subtitle: const Text('Çocuğun cihazında bu kodu girin'),
                trailing: SelectableText(
                  profile.pairingCode,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const Divider(),
              _MenuTile(
                icon: Icons.location_on_outlined,
                title: 'Konum',
                subtitle: 'Son konum ve güvenli bölgeler',
                route: Routes.childLocation(childId),
              ),
              _MenuTile(
                icon: Icons.lock_clock_outlined,
                title: 'Kısıtlamalar',
                subtitle: 'Ekran süresi, kullanım saatleri, etkinlikler',
                route: Routes.childRestrictions(childId),
              ),
              _MenuTile(
                icon: Icons.view_agenda_outlined,
                title: 'Günlük program',
                subtitle: 'Resimli rutin adımları',
                route: Routes.childSchedule(childId),
              ),
              _MenuTile(
                icon: Icons.insights_outlined,
                title: 'Raporlar',
                subtitle: 'Son 7 günün etkinlik ve duygu özeti',
                route: Routes.childReports(childId),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(route),
    );
  }
}
