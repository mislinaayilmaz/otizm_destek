import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/data/models/models.dart';
import 'package:otizm_destek/features/parent/logic/report_summary.dart';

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
        session(ActivityType.matching, daysAgo: 1, correct: 8, wrong: 2),
        session(ActivityType.matching, daysAgo: 2, correct: 2, wrong: 8),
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
    expect(report.byActivity[ActivityType.matching]!.successRate, 0.5);
    expect(report.byActivity[ActivityType.calm]!.successRate, isNull);
    expect(report.emotionCounts[Emotion.happy], 2);
  });
}
