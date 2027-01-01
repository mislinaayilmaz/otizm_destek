import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/logic/games/game_kind.dart';
import 'package:otizm_destek/backend/logic/report_summary.dart';
import 'package:otizm_destek/backend/models/models.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'session_text.dart';

/// Oyun oyun: kaç kez, ne kadar, kaç doğru, hangi sorularda zorlandı.
class ReportGames extends StatelessWidget {
  const ReportGames({super.key, required this.games});

  final Map<GameKind, GameTotals> games;

  @override
  Widget build(BuildContext context) {
    if (games.isEmpty) {
      return Text(
        context.strings.reportNoGames,
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        children: [
          for (final (i, entry) in games.entries.indexed) ...[
            if (i > 0) const Divider(indent: 64),
            _GameRow(kind: entry.key, totals: entry.value),
          ],
        ],
      ),
    );
  }
}

class _GameRow extends StatelessWidget {
  const _GameRow({required this.kind, required this.totals});

  /// Kartta en fazla bu kadar soru listelenir.
  static const _maxMistakes = 5;

  final GameKind kind;
  final GameTotals totals;

  /// Aynı yanlış bir kez yazılır; en sık yapılan başta.
  List<MapEntry<Mistake, int>> get _mistakes {
    final counts = <Mistake, int>{};
    for (final mistake in totals.mistakes) {
      counts[mistake] = (counts[mistake] ?? 0) + 1;
    }
    return counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    final memory = kind == GameKind.memory;
    return ListTile(
      isThreeLine: true,
      leading: Text(kind.emoji, style: const TextStyle(fontSize: 28)),
      title: Text(kind.title(context.strings)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              strings.reportPlays(totals.plays),
              if (totals.completed > 0)
                strings.reportCompleted(totals.completed),
              context.strings.precise(totals.time),
            ].join(' · '),
          ),
          Text(
            memory
                ? strings.reportPairs(totals.correct, totals.tries)
                : totals.wrong == 0
                ? strings.reportNoMistakes
                : strings.reportAnswers(totals.correct, totals.wrong),
          ),
          for (final entry in _mistakes.take(_maxMistakes))
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                entry.value == 1
                    ? entry.key.text(strings)
                    : strings.reportTimesMistaken(
                        entry.key.text(strings),
                        entry.value,
                      ),
                style: text.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}
