import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/time_format.dart';
import '../../../data/data_providers.dart';
import '../logic/report_summary.dart';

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
    final textTheme = Theme.of(context).textTheme;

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
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _StatCard(
                label: 'Toplam süre',
                value: TimeFormat.duration(report.totalTime),
              ),
              const SizedBox(width: 12),
              _StatCard(label: 'Oturum', value: '${report.totalSessions}'),
            ],
          ),
          const SizedBox(height: 24),
          Text('Etkinliklere göre', style: textTheme.titleMedium),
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
          const Divider(height: 32),
          Text('Duygu günlüğü', style: textTheme.titleMedium),
          const SizedBox(height: 8),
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

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label),
              const SizedBox(height: 4),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}
