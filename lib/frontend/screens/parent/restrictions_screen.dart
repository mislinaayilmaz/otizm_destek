import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Ekran süresi, kullanım saatleri, açık etkinlikler ve duyusal ayarlar.
class RestrictionsScreen extends ConsumerStatefulWidget {
  const RestrictionsScreen({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<RestrictionsScreen> createState() => _RestrictionsScreenState();
}

class _RestrictionsScreenState extends ConsumerState<RestrictionsScreen> {
  /// Kaydedilene kadar değişiklikler burada tutulur.
  ChildSettings? _draft;

  Future<void> _save() async {
    await ref
        .read(childRepositoryProvider)
        .updateSettings(widget.childId, _draft!);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Ayarlar kaydedildi')));
    }
  }

  void _update(ChildSettings settings) => setState(() => _draft = settings);

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(childProvider(widget.childId)).value?.settings;
    _draft ??= saved;
    final s = _draft;

    return Scaffold(
      appBar: AppBar(title: const Text('Kısıtlamalar')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: s == null ? null : _save,
            child: const Text('Kaydet'),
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
                const SectionHeader('Açık etkinlikler'),
                for (final activity in ActivityType.homeTiles)
                  CheckboxListTile(
                    secondary: Text(
                      activity.emoji,
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(activity.label),
                    value: s.enabledActivities.contains(activity),
                    onChanged: (on) => _update(
                      s.copyWith(
                        enabledActivities: on == true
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
