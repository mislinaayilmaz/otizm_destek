import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Ekran süresi, kullanım saatleri, açık etkinlikler ve duyusal ayarlar.
class RestrictionsScreen extends ConsumerStatefulWidget {
  const RestrictionsScreen({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<RestrictionsScreen> createState() => _RestrictionsScreenState();
}

class _RestrictionsScreenState extends ConsumerState<RestrictionsScreen>
    with FormSubmit {
  /// Kaydedilmemiş değişiklikler; değişiklik yoksa `null`.
  ChildSettings? _draft;

  Future<void> _save(ChildSettings settings) async {
    final children = ref.read(childRepositoryProvider);
    final saved = await save(
      () => children.updateSettings(widget.childId, settings),
    );
    if (!mounted) return;
    // Kaydedilen, artık kayıtlı ayar olarak akıştan gelir.
    if (saved) setState(() => _draft = null);
    final strings = context.strings;
    final closed = [
      for (final section in ActivityType.homeTiles)
        if (!settings.enabledActivities.contains(section))
          section.label(strings),
    ].join(', ');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            !saved
                ? error!
                : closed.isEmpty
                ? strings.savedAllOpen
                : strings.savedClosed(closed),
          ),
        ),
      );
  }

  void _update(ChildSettings settings) => setState(() => _draft = settings);

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(childProvider(widget.childId)).value?.settings;
    final s = _draft ?? saved;
    final changed = s != null && s != saved;
    final strings = context.strings;

    return UnsavedGuard(
      changed: changed && !loading,
      child: Scaffold(
        appBar: AppBar(title: Text(context.strings.restrictions)),
        bottomNavigationBar: SaveBar(
          note: changed ? null : strings.nothingChanged,
          loading: loading,
          onSave: changed ? () => _save(s) : null,
        ),
        body: s == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SectionHeader(context.strings.screenTime),
                  SwitchListTile(
                    title: Text(context.strings.dailyLimit),
                    subtitle: Text(context.strings.dailyLimitHint),
                    value: s.dailyLimitMinutes != null,
                    onChanged: (on) => _update(
                      on
                          ? s.copyWith(dailyLimitMinutes: 60)
                          : s.copyWith(clearDailyLimit: true),
                    ),
                  ),
                  if (s.dailyLimitMinutes != null) ...[
                    Text(context.strings.dailyLimitValue(s.dailyLimitMinutes!)),
                    Slider(
                      value: s.dailyLimitMinutes!.toDouble(),
                      min: 15,
                      max: 180,
                      divisions: 11,
                      label: context.strings.minutesShort(s.dailyLimitMinutes!),
                      onChanged: (v) =>
                          _update(s.copyWith(dailyLimitMinutes: v.round())),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    context.strings.allowedHours(
                      s.allowedFromHour,
                      s.allowedToHour,
                    ),
                  ),
                  RangeSlider(
                    values: RangeValues(
                      s.allowedFromHour.toDouble(),
                      s.allowedToHour.toDouble(),
                    ),
                    min: 0,
                    max: 24,
                    divisions: 24,
                    labels: RangeLabels(
                      '${s.allowedFromHour}:00',
                      '${s.allowedToHour}:00',
                    ),
                    onChanged: (r) {
                      if (r.end - r.start < 1) return;
                      _update(
                        s.copyWith(
                          allowedFromHour: r.start.round(),
                          allowedToHour: r.end.round(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: AppSpacing.xl),
                  SectionHeader(strings.sectionsTitle),
                  for (final activity in ActivityType.homeTiles)
                    SwitchListTile(
                      secondary: Text(
                        activity.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(activity.label(context.strings)),
                      subtitle: Text(
                        s.enabledActivities.contains(activity)
                            ? strings.sectionOpen
                            : activity == ActivityType.walkie
                            ? strings.walkieClosed
                            : strings.sectionClosed,
                      ),
                      value: s.enabledActivities.contains(activity),
                      onChanged: (on) => _update(
                        s.copyWith(
                          enabledActivities: on
                              ? {...s.enabledActivities, activity}
                              : ({...s.enabledActivities}..remove(activity)),
                        ),
                      ),
                    ),
                  const Divider(height: AppSpacing.xl),
                  SectionHeader(context.strings.difficulty),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(
                        value: 1,
                        label: Text(context.strings.difficultyEasy),
                      ),
                      ButtonSegment(
                        value: 2,
                        label: Text(context.strings.difficultyMedium),
                      ),
                      ButtonSegment(
                        value: 3,
                        label: Text(context.strings.difficultyHard),
                      ),
                    ],
                    selected: {s.difficulty},
                    onSelectionChanged: (v) =>
                        _update(s.copyWith(difficulty: v.first)),
                  ),
                  const Divider(height: AppSpacing.xl),
                  SectionHeader(context.strings.sensorySettings),
                  SwitchListTile(
                    title: Text(context.strings.sounds),
                    subtitle: Text(context.strings.soundsHint),
                    value: s.soundEnabled,
                    onChanged: (v) => _update(s.copyWith(soundEnabled: v)),
                  ),
                  SwitchListTile(
                    title: Text(context.strings.animations),
                    subtitle: Text(context.strings.animationsHint),
                    value: s.animationsEnabled,
                    onChanged: (v) => _update(s.copyWith(animationsEnabled: v)),
                  ),
                ],
              ),
      ),
    );
  }
}
