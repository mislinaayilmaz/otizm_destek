import 'package:otizm_destek/backend/models/models.dart';

/// Bir etkinlik türü için toplamlar.
class ActivityTotals {
  const ActivityTotals({
    required this.sessions,
    required this.time,
    required this.correct,
    required this.wrong,
  });

  final int sessions;
  final Duration time;
  final int correct;
  final int wrong;

  /// Oyunlarda doğru cevap oranı (0–1); cevap yoksa `null`.
  double? get successRate {
    final total = correct + wrong;
    return total == 0 ? null : correct / total;
  }
}

/// Ebeveyn raporu: son [days] gündeki oturum ve duygu kayıtlarının özeti.
class ReportSummary {
  ReportSummary._(this.totalTime, this.byActivity, this.emotionCounts);

  factory ReportSummary.fromRecords({
    required List<ActivitySession> sessions,
    required List<EmotionEntry> emotions,
    required DateTime now,
    int days = 7,
  }) {
    final since = now.subtract(Duration(days: days));
    final recent = sessions.where((s) => s.startedAt.isAfter(since));

    final byActivity = <ActivityType, ActivityTotals>{};
    var totalTime = Duration.zero;
    for (final s in recent) {
      final prev = byActivity[s.activity];
      byActivity[s.activity] = ActivityTotals(
        sessions: (prev?.sessions ?? 0) + 1,
        time: (prev?.time ?? Duration.zero) + s.duration,
        correct: (prev?.correct ?? 0) + s.correct,
        wrong: (prev?.wrong ?? 0) + s.wrong,
      );
      totalTime += s.duration;
    }

    final emotionCounts = <Emotion, int>{};
    for (final e in emotions.where((e) => e.at.isAfter(since))) {
      emotionCounts[e.emotion] = (emotionCounts[e.emotion] ?? 0) + 1;
    }

    return ReportSummary._(totalTime, byActivity, emotionCounts);
  }

  final Duration totalTime;
  final Map<ActivityType, ActivityTotals> byActivity;
  final Map<Emotion, int> emotionCounts;

  int get totalSessions =>
      byActivity.values.fold(0, (sum, totals) => sum + totals.sessions);
}
