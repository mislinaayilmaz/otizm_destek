import 'package:flutter_test/flutter_test.dart';

import 'package:otizm_destek/backend/logic/games/game_kind.dart';
import 'package:otizm_destek/backend/logic/report_summary.dart';
import 'package:otizm_destek/backend/models/models.dart';

void main() {
  final now = DateTime(2026, 11, 3, 12);

  ActivitySession session(
    ActivityType type, {
    required int daysAgo,
    int minutes = 10,
    int correct = 0,
    int wrong = 0,
    String? item,
    List<Mistake> mistakes = const [],
    int completed = 0,
  }) {
    final start = now.subtract(Duration(days: daysAgo));
    return ActivitySession(
      id: '$type$daysAgo',
      childId: 'c',
      activity: type,
      startedAt: start,
      endedAt: start.add(Duration(minutes: minutes)),
      correct: correct,
      wrong: wrong,
      item: item,
      mistakes: mistakes,
      completed: completed,
    );
  }

  test('son 7 gün toplanır, eskiler dışarıda kalır', () {
    final report = ReportSummary.fromRecords(
      sessions: [
        session(
          ActivityType.games,
          daysAgo: 1,
          correct: 8,
          wrong: 2,
          item: 'colors',
        ),
        session(
          ActivityType.games,
          daysAgo: 2,
          correct: 2,
          wrong: 8,
          item: 'match',
        ),
        session(ActivityType.calm, daysAgo: 3, minutes: 5),
        session(ActivityType.calm, daysAgo: 10),
      ],
      emotions: [
        EmotionEntry(id: '1', childId: 'c', emotion: Emotion.happy, at: now),
        EmotionEntry(id: '2', childId: 'c', emotion: Emotion.happy, at: now),
      ],
      now: now,
    );

    expect(report.totalSessions, 3);
    expect(report.totalTime, const Duration(minutes: 25));
    expect(report.byActivity[ActivityType.games]!.successRate, 0.5);
    expect(report.byActivity[ActivityType.calm]!.successRate, isNull);
    expect(report.emotionCounts[Emotion.happy], 2);
  });

  test('günlük kullanım: bugün dahil 7 takvim günü, eskiden yeniye', () {
    final report = ReportSummary.fromRecords(
      sessions: [
        session(ActivityType.games, daysAgo: 0, minutes: 12),
        session(ActivityType.videos, daysAgo: 0, minutes: 3),
        session(ActivityType.calm, daysAgo: 6, minutes: 4),
        session(ActivityType.calm, daysAgo: 7, minutes: 30),
      ],
      emotions: const [],
      now: now,
    );

    expect(report.daily, hasLength(7));
    expect(report.daily.first.day, DateTime(2026, 10, 28));
    expect(report.daily.last.day, DateTime(2026, 11, 3));
    expect(report.daily.last.time, const Duration(minutes: 15));
    expect(report.daily.first.time, const Duration(minutes: 4));
    expect(
      report.totalTime,
      const Duration(minutes: 19),
      reason: '8 gün önceki dışarıda',
    );
    expect(
      report.byActivity.keys.first,
      ActivityType.games,
      reason: 'en uzun süre üstte',
    );
    expect(report.successRate, isNull);
  });

  group('eski sürüm kayıtları', () {
    test('ilk sürümün etkinlik adları yenilerine çevrilir', () {
      expect(ActivityType.tryParse('matching'), ActivityType.games);
      expect(ActivityType.tryParse('emotions'), ActivityType.companion);
      expect(ActivityType.tryParse('bilinmeyen'), isNull);
    });

    test('okunamayan oturum kaydı atlanır, rapor çökmez', () {
      final base = {'childId': 'c', 'startedAt': 1, 'endedAt': 2};
      expect(
        ActivitySession.tryFromMap('a', {
          ...base,
          'activity': 'emotions',
        })?.activity,
        ActivityType.companion,
      );
      expect(
        ActivitySession.tryFromMap('b', {...base, 'activity': 'yok'}),
        isNull,
      );
      expect(ActivitySession.tryFromMap('c', {'activity': 'games'}), isNull);
    });

    test('ilk sürümde kaydedilen ayarlarda yeni bölümler açık sayılır', () {
      final v1 = ChildSettings.fromMap({
        'enabledActivities': [
          'schedule',
          'communication',
          'emotions',
          'matching',
          'calm',
        ],
      });
      expect(v1.enabledActivities, containsAll(ActivityType.values));

      // Yeni sürümde ebeveynin kapattığı bölüm kapalı kalır.
      final v2 = ChildSettings.fromMap(
        const ChildSettings(enabledActivities: {ActivityType.games}).toMap(),
      );
      expect(v2.enabledActivities, {ActivityType.games});
    });
  });

  test('her oyunun kendi toplamı ve yanlışları vardır', () {
    const mistake = Mistake(
      question: 'Kırmızı olanı bul',
      picked: 'Mavi',
      expected: 'Kırmızı',
    );
    final report = ReportSummary.fromRecords(
      sessions: [
        session(
          ActivityType.games,
          daysAgo: 0,
          correct: 5,
          wrong: 1,
          item: 'colors',
          mistakes: const [mistake],
          completed: 1,
        ),
        session(ActivityType.games, daysAgo: 1, correct: 5, item: 'colors'),
        session(ActivityType.games, daysAgo: 1, correct: 4, item: 'memory'),
      ],
      emotions: const [],
      now: now,
    );
    final colors = report.games[GameKind.colors]!;
    expect(colors.plays, 2);
    expect(colors.completed, 1);
    expect(colors.correct, 10);
    expect(colors.wrong, 1);
    expect(colors.mistakes, [mistake]);
    expect(report.games.keys, [GameKind.colors, GameKind.memory]);
  });

  test('hangi oyun olduğu yazmayan eski kayıt doğru oranını etkilemez', () {
    // Eski sürüm Hafıza'da eşi olmayan kartları "yanlış" sayıyordu.
    final report = ReportSummary.fromRecords(
      sessions: [
        session(ActivityType.games, daysAgo: 0, correct: 4, wrong: 4),
        session(ActivityType.games, daysAgo: 0, correct: 5, item: 'match'),
      ],
      emotions: const [],
      now: now,
    );
    expect(report.successRate, 1);
  });

  test('zaman çizelgesi güne göre, en yeni kayıt başta', () {
    final report = ReportSummary.fromRecords(
      sessions: [
        session(ActivityType.calm, daysAgo: 1),
        session(ActivityType.games, daysAgo: 0, item: 'match'),
        session(ActivityType.videos, daysAgo: 1, minutes: 3),
      ],
      emotions: const [],
      now: now,
    );
    expect(report.timeline.map((d) => d.day.day), [3, 2]);
    expect(report.timeline.first.sessions.single.item, 'match');
    expect(report.timeline.last.sessions, hasLength(2));
  });
}
