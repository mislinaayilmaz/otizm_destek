import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/logic/report_summary.dart';
import 'package:otizm_destek/backend/models/models.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'session_text.dart';

/// Gün gün ne açıldı, ne zaman başladı ve bitti. Son gün açık gelir,
/// öncekiler dokununca açılır.
class ReportTimeline extends StatelessWidget {
  const ReportTimeline({super.key, required this.days});

  final List<DayLog> days;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, log) in days.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: AppCard(
            padding: EdgeInsets.zero,
            child: ExpansionTile(
              key: PageStorageKey('gun-${log.day.toIso8601String()}'),
              initiallyExpanded: i == 0,
              shape: const Border(),
              title: Text(
                context.strings.day(log.day),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              children: [
                for (final session in log.sessions) _SessionRow(session),
              ],
            ),
          ),
        ),
    ],
  );
}

class _SessionRow extends StatelessWidget {
  _SessionRow(this.session) : super(key: ValueKey('oturum-${session.id}'));

  final ActivitySession session;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    final start = TimeFormat.hourMinute(session.startedAt);
    final end = TimeFormat.hourMinute(session.endedAt);
    final result = session.result(strings);

    return ExpansionTile(
      shape: const Border(),
      leading: Text(session.emoji, style: const TextStyle(fontSize: 26)),
      title: Text(session.title(context.strings)),
      subtitle: Text(
        [
          '${start == end ? start : '$start – $end'}'
              ' · ${context.strings.precise(session.duration)}',
          ?result,
        ].join('\n'),
      ),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      childrenPadding: const EdgeInsets.fromLTRB(
        72,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      children: [
        Text(
          strings.reportStarted(TimeFormat.hourMinuteSecond(session.startedAt)),
          style: text.bodyMedium,
        ),
        Text(
          strings.reportEnded(TimeFormat.hourMinuteSecond(session.endedAt)),
          style: text.bodyMedium,
        ),
        if (session.mistakes.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(strings.reportMistakes, style: text.titleSmall),
          for (final mistake in session.mistakes)
            Text(mistake.text(strings), style: text.bodyMedium),
        ],
      ],
    );
  }
}
