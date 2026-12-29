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
        if (!settings.enabledActivities.contains(section)) section.label,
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

    return Scaffold(
      appBar: AppBar(title: const Text('Kısıtlamalar')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!changed) ...[
                Text(
                  strings.nothingChanged,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              PrimaryButton(
                label: strings.save,
                loading: loading,
                onPressed: changed ? () => _save(s) : null,
              ),
            ],
          ),
        ),
      ),
      body: s == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SectionHeader('Ekran süresi'),
                SwitchListTile(
                  title: const Text('Günlük süre sınırı'),
                  subtitle: const Text(
                    'Oyunlar, Videolar ve Konuşalım sayılır',
                  ),
                  value: s.dailyLimitMinutes != null,
                  onChanged: (on) => _update(
                    on
                        ? s.copyWith(dailyLimitMinutes: 60)
                        : s.copyWith(clearDailyLimit: true),
                  ),
                ),
                if (s.dailyLimitMinutes != null) ...[
                  Text('Günde ${s.dailyLimitMinutes} dakika'),
                  Slider(
                    value: s.dailyLimitMinutes!.toDouble(),
                    min: 15,
                    max: 180,
                    divisions: 11,
                    label: '${s.dailyLimitMinutes} dk',
                    onChanged: (v) =>
                        _update(s.copyWith(dailyLimitMinutes: v.round())),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Kullanım saatleri: ${s.allowedFromHour}:00 – ${s.allowedToHour}:00',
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
                    title: Text(activity.label),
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
                const SectionHeader('Oyun zorluğu'),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('Kolay')),
                    ButtonSegment(value: 2, label: Text('Orta')),
                    ButtonSegment(value: 3, label: Text('Zor')),
                  ],
                  selected: {s.difficulty},
                  onSelectionChanged: (v) =>
                      _update(s.copyWith(difficulty: v.first)),
                ),
                const Divider(height: AppSpacing.xl),
                const SectionHeader('Duyusal ayarlar'),
                SwitchListTile(
                  title: const Text('Sesler'),
                  subtitle: const Text(
                    'Bulut, yönergeler ve videolar. Kapalıyken de Kartlar '
                    'konuşur: çocuğunuzun kendi sözüdür.',
                  ),
                  value: s.soundEnabled,
                  onChanged: (v) => _update(s.copyWith(soundEnabled: v)),
                ),
                SwitchListTile(
                  title: const Text('Animasyonlar'),
                  subtitle: const Text(
                    'Kapalıyken ekranlar tamamen durağan olur',
                  ),
                  value: s.animationsEnabled,
                  onChanged: (v) => _update(s.copyWith(animationsEnabled: v)),
                ),
              ],
            ),
    );
  }
}
