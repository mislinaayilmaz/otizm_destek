import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/data_providers.dart';
import '../../../data/repositories/repository_providers.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/empty_state.dart';

/// Ebeveynin çocuğun görsel günlük programını düzenlediği ekran.
class ScheduleEditorScreen extends ConsumerWidget {
  const ScheduleEditorScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(scheduleProvider(childId));
    final repository = ref.read(scheduleRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Günlük Program'),
        actions: [
          IconButton(
            tooltip: 'Yeni gün: tüm adımları sıfırla',
            icon: const Icon(Icons.restart_alt),
            onPressed: () => repository.resetDay(childId),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Adım ekle',
        onPressed: () => showDialog<void>(
          context: context,
          builder: (_) => _AddStepDialog(childId: childId),
        ),
        child: const Icon(Icons.add),
      ),
      body: AsyncValueView(
        value: schedule,
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              emoji: '📅',
              message: 'Programda adım yok.',
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              for (final item in items)
                ListTile(
                  leading: Text(
                    item.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                  title: Text(item.title),
                  subtitle: Text(
                    [
                      ?item.timeLabel,
                      item.done ? 'Tamamlandı' : 'Bekliyor',
                    ].join(' · '),
                  ),
                  trailing: IconButton(
                    tooltip: 'Sil',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => repository.removeItem(childId, item.id),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _AddStepDialog extends ConsumerStatefulWidget {
  const _AddStepDialog({required this.childId});

  final String childId;

  @override
  ConsumerState<_AddStepDialog> createState() => _AddStepDialogState();
}

class _AddStepDialogState extends ConsumerState<_AddStepDialog> {
  // TODO(içerik): Emoji yerine açık lisanslı piktogram seti (ör. ARASAAC).
  static const _pictures = [
    '🌞',
    '🪥',
    '🚿',
    '👕',
    '🥣',
    '🍎',
    '🏫',
    '🚌',
    '📚',
    '🧸',
    '🎨',
    '🛝',
    '🍲',
    '🛁',
    '📖',
    '🌙',
  ];

  final _title = TextEditingController();
  final _time = TextEditingController();
  String _emoji = _pictures.first;

  @override
  void dispose() {
    _title.dispose();
    _time.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_title.text.trim().isEmpty) return;
    await ref
        .read(scheduleRepositoryProvider)
        .addItem(
          widget.childId,
          title: _title.text,
          emoji: _emoji,
          timeLabel: _time.text.trim().isEmpty ? null : _time.text.trim(),
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Adım ekle'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Adım (ör. Elini yıka)',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _time,
              keyboardType: TextInputType.datetime,
              decoration: const InputDecoration(
                labelText: 'Saat (isteğe bağlı)',
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final p in _pictures)
                  ChoiceChip(
                    label: Text(p, style: const TextStyle(fontSize: 22)),
                    selected: _emoji == p,
                    onSelected: (_) => setState(() => _emoji = p),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(onPressed: _add, child: const Text('Ekle')),
      ],
    );
  }
}
