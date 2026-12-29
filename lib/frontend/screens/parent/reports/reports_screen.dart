import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/report_summary.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/screens/parent/widgets/stat_card.dart';
import 'package:otizm_destek/frontend/screens/parent/widgets/weekly_usage_chart.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'report_games.dart';
import 'report_timeline.dart';

/// Son 7 günün etkinlik ve duygu özeti.
class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key, required this.childId});

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider(childId));
    final emotions = ref.watch(emotionsProvider(childId));
    final child = ref.watch(childProvider(childId)).value;

    // İki akış birlikte beklenir; biri hata verirse sonsuz yükleme yerine hata görünür.
    final AsyncValue<ReportSummary> report = switch ((sessions, emotions)) {
      (AsyncData(value: final s), AsyncData(value: final e)) => AsyncData(
        ReportSummary.fromRecords(
          sessions: s,
          emotions: e,
          now: DateTime.now(),
        ),
      ),
      (AsyncError(:final error, :final stackTrace), _) ||
      (
        _,
        AsyncError(:final error, :final stackTrace),
      ) => AsyncError(error, stackTrace),
      _ => const AsyncLoading(),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(child == null ? 'Raporlar' : '${child.name} · Raporlar'),
      ),
      body: AsyncValueView(
        value: report,
        data: (r) => _ReportBody(report: r),
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody({required this.report});

  final ReportSummary report;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final success = report.successRate;

    if (report.totalSessions == 0 && report.recentEmotions.isEmpty) {
      return const EmptyState(
        emoji: '📊',
        message: 'Son 7 günde kayıt yok',
        detail:
            'Çocuğunuz uygulamayı kullandıkça süreler, oyun sonuçları ve '
            'duygular burada görünür.',
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      children: [
        Text('Son 7 gün', style: text.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Toplam',
                value: TimeFormat.precise(report.totalTime),
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: StatCard(
                label: 'Günlük ort.',
                value: TimeFormat.duration(report.dailyAverage),
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 4),
            Expanded(
              child: StatCard(
                label: 'Oyunda doğru',
                value: success == null ? '—' : '%${(success * 100).round()}',
              ),
            ),
          ],
        ),
        const SectionHeader('Günlük kullanım'),
        AppCard(child: WeeklyUsageChart(daily: report.daily)),
        if (report.timeline.isNotEmpty) ...[
          SectionHeader(context.strings.reportTimeline),
          ReportTimeline(days: report.timeline),
        ],
        SectionHeader(context.strings.reportGames),
        ReportGames(games: report.games),
        const SectionHeader('Bölümlere göre'),
        if (report.byActivity.isEmpty)
          Text('Bu hafta bölüm kullanımı yok.', style: text.bodyMedium)
        else
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: [
                for (final (i, entry) in report.byActivity.entries.indexed) ...[
                  if (i > 0) const Divider(indent: 64),
                  _ActivityRow(activity: entry.key, totals: entry.value),
                ],
              ],
            ),
          ),
        const SectionHeader('Duygu günlüğü'),
        if (report.recentEmotions.isEmpty)
          Text(
            'Bu hafta duygu seçilmedi. Çocuğunuz ana ekranda '
            '"Bugün nasıl hissediyorsun?" sorusuna cevap verince burada görünür.',
            style: text.bodyMedium,
          )
        else ...[
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final e in report.emotionCounts.entries)
                Chip(label: Text('${e.key.emoji} ${e.key.label} × ${e.value}')),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              children: [
                for (final e in report.recentEmotions.take(10))
                  ListTile(
                    leading: Text(
                      e.emotion.emoji,
                      style: const TextStyle(fontSize: 26),
                    ),
                    title: Text(e.emotion.label),
                    trailing: Text(
                      '${TimeFormat.day(e.at)} ${TimeFormat.hourMinute(e.at)}',
                      style: text.bodyMedium,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.activity, required this.totals});

  final ActivityType activity;
  final ActivityTotals totals;

  @override
  Widget build(BuildContext context) {
    final rate = totals.successRate;
    return ListTile(
      leading: Text(activity.emoji, style: const TextStyle(fontSize: 28)),
      title: Text(activity.label),
      subtitle: Text(
        '${totals.sessions} oturum · ${TimeFormat.precise(totals.time)}',
      ),
      trailing: rate == null
          ? null
          : StatusPill(
              label: '%${(rate * 100).round()} doğru',
              color: AppColors.success,
              background: AppColors.successSoft,
            ),
    );
  }
}
