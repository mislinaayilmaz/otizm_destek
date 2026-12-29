import 'package:otizm_destek/backend/models/models.dart';

import 'games/game_kind.dart';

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

/// Bir oyunun toplamları ve yanlış yapılan sorular (en yenisi başta).
class GameTotals {
  int plays = 0;
  int completed = 0;
  Duration time = Duration.zero;
  int correct = 0;
  int wrong = 0;
  int tries = 0;
  final mistakes = <Mistake>[];

  void _add(ActivitySession session) {
    plays++;
    completed += session.completed;
    time += session.duration;
    correct += session.correct;
    wrong += session.wrong;
    tries += session.tries;
    mistakes.addAll(session.mistakes);
  }
}

/// Bir günde yapılanlar, en yenisi başta (zaman çizelgesi).
class DayLog {
  const DayLog(this.day, this.sessions);

  final DateTime day;
  final List<ActivitySession> sessions;
}

/// Bir günün toplam kullanımı (grafik için).
class DailyUsage {
  const DailyUsage(this.day, this.time);

  /// Günün başlangıcı (yerel saat, 00:00).
  final DateTime day;
  final Duration time;
}

/// Ebeveyn raporu: bugün dahil son [days] takvim gününün özeti.
class ReportSummary {
  ReportSummary._({
    required this.totalTime,
    required this.byActivity,
    required this.emotionCounts,
    required this.daily,
    required this.recentEmotions,
    required this.games,
    required this.timeline,
  });

  factory ReportSummary.fromRecords({
    required List<ActivitySession> sessions,
    required List<EmotionEntry> emotions,
    required DateTime now,
    int days = 7,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final since = DateTime(today.year, today.month, today.day - (days - 1));
    final recent = [
      for (final s in sessions)
        if (!s.startedAt.isBefore(since)) s,
    ]..sort((a, b) => b.startedAt.compareTo(a.startedAt));

    final byActivity = <ActivityType, ActivityTotals>{};
    final perDay = List.filled(days, Duration.zero);
    final games = <GameKind, GameTotals>{};
    final timeline = <DayLog>[];
    var totalTime = Duration.zero;
    for (final s in recent) {
      final at = s.startedAt;
      final day = DateTime(at.year, at.month, at.day);
      if (timeline.isEmpty || timeline.last.day != day) {
        timeline.add(DayLog(day, []));
      }
      timeline.last.sessions.add(s);
      final kind = s.activity == ActivityType.games
          ? GameKind.tryParse(s.item)
          : null;
      if (kind != null) (games[kind] ??= GameTotals())._add(s);
      // Eski sürüm Hafıza'da eşi olmayan kartları yanlış sayıyor ve hangi
      // oyun olduğunu yazmıyordu; o kayıtların cevapları orana katılmaz.
      final rated = kind != null;
      final prev = byActivity[s.activity];
      byActivity[s.activity] = ActivityTotals(
        sessions: (prev?.sessions ?? 0) + 1,
        time: (prev?.time ?? Duration.zero) + s.duration,
        correct: (prev?.correct ?? 0) + (rated ? s.correct : 0),
        wrong: (prev?.wrong ?? 0) + (rated ? s.wrong : 0),
      );
      totalTime += s.duration;
      final dayIndex = day.difference(since).inDays;
      if (dayIndex >= 0 && dayIndex < days) perDay[dayIndex] += s.duration;
    }

    final weekEmotions = [
      for (final e in emotions)
        if (!e.at.isBefore(since)) e,
    ]..sort((a, b) => b.at.compareTo(a.at));
    final emotionCounts = <Emotion, int>{};
    for (final e in weekEmotions) {
      emotionCounts[e.emotion] = (emotionCounts[e.emotion] ?? 0) + 1;
    }

    return ReportSummary._(
      totalTime: totalTime,
      // En çok vakit geçirilen bölüm üstte.
      byActivity: Map.fromEntries(
        byActivity.entries.toList()
          ..sort((a, b) => b.value.time.compareTo(a.value.time)),
      ),
      emotionCounts: emotionCounts,
      daily: [
        for (var i = 0; i < days; i++)
          DailyUsage(
            DateTime(since.year, since.month, since.day + i),
            perDay[i],
          ),
      ],
      recentEmotions: weekEmotions,
      games: Map.fromEntries(
        games.entries.toList()
          ..sort((a, b) => b.value.plays.compareTo(a.value.plays)),
      ),
      timeline: timeline,
    );
  }

  final Duration totalTime;
  final Map<ActivityType, ActivityTotals> byActivity;
  final Map<Emotion, int> emotionCounts;

  /// Eskiden yeniye, her gün için bir değer (kullanım olmayan günler 0).
  final List<DailyUsage> daily;

  /// Dönemdeki duygu kayıtları, en yenisi başta.
  final List<EmotionEntry> recentEmotions;

  /// Oyun oyun toplamlar, en çok oynanan başta.
  final Map<GameKind, GameTotals> games;

  /// Gün gün bütün oturumlar; en yeni gün ve en yeni oturum başta.
  final List<DayLog> timeline;

  int get totalSessions =>
      byActivity.values.fold(0, (sum, totals) => sum + totals.sessions);

  /// Tüm oyunlardaki doğru cevap oranı; oyun oynanmadıysa `null`.
  double? get successRate {
    var correct = 0, wrong = 0;
    for (final t in byActivity.values) {
      correct += t.correct;
      wrong += t.wrong;
    }
    return correct + wrong == 0 ? null : correct / (correct + wrong);
  }

  /// Ortalama günlük kullanım (dönemdeki tüm günler üzerinden).
  Duration get dailyAverage => totalTime ~/ daily.length;
}
