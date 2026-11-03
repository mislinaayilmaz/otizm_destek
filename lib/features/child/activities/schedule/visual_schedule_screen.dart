import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/services/speech_service.dart';
import '../../../../data/data_providers.dart';
import '../../../../data/models/models.dart';
import '../../../../data/repositories/repository_providers.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../pairing/controllers/pairing_controller.dart';
import '../../widgets/child_page.dart';

/// Görsel günlük program: "Şimdi" ve "Sonra" kartlarıyla günün adımları.
///
/// Çocuk bir sonraki adımı önceden görür; geçişler sürpriz olmaz.
class VisualScheduleScreen extends ConsumerWidget {
  const VisualScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childId = ref.watch(pairedChildIdProvider)!;
    final schedule = ref.watch(scheduleProvider(childId));

    Future<void> complete(ScheduleItem item) async {
      await ref
          .read(scheduleRepositoryProvider)
          .setDone(childId, item.id, done: true);
      await ref.read(childRepositoryProvider).addStars(childId, 1);
      await ref
          .read(speechServiceProvider)
          .speak('Aferin! ${item.title} bitti.');
    }

    return ChildPage(
      activity: ActivityType.schedule,
      body: AsyncValueView(
        value: schedule,
        data: (items) {
          final remaining = items.where((i) => !i.done).toList();
          final now = remaining.firstOrNull;
          final next = remaining.skip(1).firstOrNull;

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (now == null)
                  const _AllDone()
                else ...[
                  _StepCard(label: 'Şimdi', item: now, large: true),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.success,
                      minimumSize: const Size.fromHeight(72),
                    ),
                    onPressed: () => complete(now),
                    icon: const Icon(Icons.check_rounded, size: 36),
                    label: const Text('Bitti'),
                  ),
                  if (next != null) ...[
                    const SizedBox(height: 24),
                    _StepCard(label: 'Sonra', item: next, large: false),
                  ],
                ],
                const Spacer(),
                _DayStrip(items: items),
                // Sakinleşme butonu için boşluk.
                const SizedBox(height: 88),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.label,
    required this.item,
    required this.large,
  });

  final String label;
  final ScheduleItem item;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(large ? 24 : 16),
      decoration: BoxDecoration(
        color: large ? AppColors.calmBlue : AppColors.childSurface,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Text(item.emoji, style: TextStyle(fontSize: large ? 88 : 48)),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    color: AppColors.childTextSoft,
                  ),
                ),
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: large ? 30 : 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (item.timeLabel != null)
                  Text(item.timeLabel!, style: const TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Günün tüm adımları küçük resimlerle; bitenler işaretli.
class _DayStrip extends StatelessWidget {
  const _DayStrip({required this.items});

  final List<ScheduleItem> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final item = items[i];
          return Opacity(
            opacity: item.done ? 0.4 : 1,
            child: Container(
              width: 64,
              decoration: BoxDecoration(
                color: AppColors.childSurface,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Text(
                item.done ? '✅' : item.emoji,
                style: const TextStyle(fontSize: 32),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AllDone extends StatelessWidget {
  const _AllDone();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Text('🌟', style: TextStyle(fontSize: 96)),
          SizedBox(height: 16),
          Text(
            'Harika! Bugünkü adımların bitti.',
            style: TextStyle(fontSize: 24),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
