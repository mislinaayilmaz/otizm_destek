import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/empty_state.dart';
import '../controllers/parent_providers.dart';
import '../widgets/child_status_line.dart';

/// Ebeveyn ana sayfası: çocukların listesi ve anlık durumları.
class ParentDashboardScreen extends ConsumerWidget {
  const ParentDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(myChildrenProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Çocuklarım'),
        actions: [
          IconButton(
            tooltip: 'Ayarlar',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(Routes.parentSettings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.addChild),
        icon: const Icon(Icons.add),
        label: const Text('Çocuk ekle'),
      ),
      body: AsyncValueView(
        value: children,
        data: (list) {
          if (list.isEmpty) {
            return const EmptyState(
              emoji: '👶',
              message: 'Henüz çocuk profili yok.\n"Çocuk ekle" ile başlayın.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final child = list[i];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Text(
                    child.avatar,
                    style: const TextStyle(fontSize: 40),
                  ),
                  title: Text('${child.name}, ${child.age} yaş'),
                  subtitle: ChildStatusLine(childId: child.id),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(Routes.childDetail(child.id)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
