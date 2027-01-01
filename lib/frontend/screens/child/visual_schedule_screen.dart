import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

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
      final done = context.strings.scheduleStepSpoken(item.title);
      await ref
          .read(scheduleRepositoryProvider)
          .setDone(childId, item.id, done: true);
      await ref.read(childRepositoryProvider).addStars(childId, 1);
      await ref.read(guideSpeechProvider).speak(done);
    }

    return ChildPage.activity(
      ActivityType.schedule,
      body: AsyncValueView(
        value: schedule,
        data: (items) {
          final remaining = items.where((i) => !i.done).toList();
          final now = remaining.firstOrNull;
          final next = remaining.skip(1).firstOrNull;

          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (now == null)
                  Expanded(
                    child: ChildMessage(
                      emoji: '🌟',
                      title: context.strings.gameGreat,
                      message: context.strings.scheduleAllDone,
                    ),
                  )
                else ...[
                  _StepCard(
                    label: context.strings.scheduleNow,
                    item: now,
                    large: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ChildButton(
                    label: context.strings.scheduleDone,
                    icon: Icons.check_rounded,
                    color: AppColors.childSuccess,
                    onPressed: () => complete(now),
                  ),
                  if (next != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _StepCard(
                      label: context.strings.scheduleNext,
                      item: next,
                      large: false,
                    ),
                  ],
                  const Spacer(),
                ],
                _DayStrip(items: items),
                const SizedBox(height: ChildUi.dockClearance),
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
      padding: EdgeInsets.all(large ? AppSpacing.lg : AppSpacing.md),
      decoration: BoxDecoration(
        color: large ? AppColors.sky : AppColors.childSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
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
