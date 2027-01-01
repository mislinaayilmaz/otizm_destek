import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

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
        title: Text(context.strings.dailySchedule),
        actions: [
          IconButton(
            tooltip: context.strings.scheduleReset,
            icon: const Icon(Icons.restart_alt),
            onPressed: () => repository.resetDay(childId),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: context.strings.scheduleAddStep,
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
            return EmptyState(
              emoji: '📅',
              message: context.strings.scheduleEmpty,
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
                      item.done
                          ? context.strings.stepCompleted
                          : context.strings.stepWaiting,
                    ].join(' · '),
                  ),
                  trailing: IconButton(
                    tooltip: context.strings.delete,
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

class _AddStepDialogState extends ConsumerState<_AddStepDialog>
    with FormSubmit {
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
  final _emoji = TextEditingController(text: _pictures.first);
  String? _time;

  @override
  void dispose() {
    _title.dispose();
    _emoji.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final schedule = ref.read(scheduleRepositoryProvider);
    final added = await save(
      () => schedule.addItem(
        widget.childId,
        title: _title.text,
        emoji: _emoji.text,
        timeLabel: _time,
      ),
    );
    if (added && mounted) Navigator.of(context).pop();
  }

  Future<void> _pickTime() async {
    FocusScope.of(context).unfocus();
    final time = await pickTime(context, initial: _time);
    if (time != null && mounted) setState(() => _time = time);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    final time = _time;
    return AlertDialog(
      title: Text(context.strings.scheduleAddStep),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              inputFormatters: Typing.title(),
              decoration: InputDecoration(labelText: context.strings.stepName),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(strings.timeOptional, style: text.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickTime,
                    icon: const Icon(Icons.schedule_rounded),
                    label: Text(time ?? strings.pickTime),
                  ),
                ),
                if (time != null)
                  IconButton(
                    tooltip: strings.clearTime,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(() => _time = null),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            EmojiField(
              controller: _emoji,
              suggestions: _pictures,
              hint: strings.emojiHint,
            ),
            ErrorText(error),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.strings.cancel),
        ),
        FilledButton(
          onPressed: loading || _title.text.trim().isEmpty ? null : _add,
          child: Text(context.strings.add),
        ),
      ],
    );
  }
}
