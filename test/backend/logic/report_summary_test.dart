import 'package:flutter_test/flutter_test.dart';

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
    );
  }

  test('son 7 gün toplanır, eskiler dışarıda kalır', () {
    final report = ReportSummary.fromRecords(
      sessions: [
        session(ActivityType.games, daysAgo: 1, correct: 8, wrong: 2),
        session(ActivityType.games, daysAgo: 2, correct: 2, wrong: 8),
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
}
