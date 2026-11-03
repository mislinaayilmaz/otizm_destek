import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/report_summary.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/screens/parent/widgets/stat_card.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Son 7 günün etkinlik ve duygu özeti.
///
/// TODO(rapor): Günlük kullanım grafiği (fl_chart) ve PDF dışa aktarma.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider(childId)).value;
    final emotions = ref.watch(emotionsProvider(childId)).value;

    if (sessions == null || emotions == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final report = ReportSummary.fromRecords(
      sessions: sessions,
      emotions: emotions,
      now: DateTime.now(),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Raporlar · Son 7 gün')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Toplam süre',
                  value: TimeFormat.duration(report.totalTime),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: StatCard(
                  label: 'Oturum',
                  value: '${report.totalSessions}',
                ),
              ),
            ],
          ),
          const SectionHeader('Etkinliklere göre'),
          if (report.byActivity.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Bu hafta etkinlik kaydı yok.'),
            ),
          for (final entry in report.byActivity.entries)
            ListTile(
              leading: Text(
                entry.key.emoji,
                style: const TextStyle(fontSize: 28),
              ),
              title: Text(entry.key.label),
              subtitle: Text(
                '${entry.value.sessions} oturum · ${TimeFormat.duration(entry.value.time)}',
              ),
              trailing: entry.value.successRate == null
                  ? null
                  : Text('%${(entry.value.successRate! * 100).round()} doğru'),
            ),
          const Divider(height: AppSpacing.xl),
          const SectionHeader('Duygu günlüğü'),
          if (report.emotionCounts.isEmpty)
            const Text('Bu hafta duygu kaydı yok.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in report.emotionCounts.entries)
                  Chip(
                    label: Text('${e.key.emoji} ${e.key.label} × ${e.value}'),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
