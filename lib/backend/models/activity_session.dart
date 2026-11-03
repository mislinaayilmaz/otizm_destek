import 'activity_type.dart';

/// Çocuğun bir etkinlikte geçirdiği tek oturum; ebeveyn raporları bundan üretilir.
class ActivitySession {
  const ActivitySession({
    required this.id,
    required this.childId,
    required this.activity,
    required this.startedAt,
    required this.endedAt,
    this.correct = 0,
    this.wrong = 0,
  });

  final String id;
  final String childId;
  final ActivityType activity;
  final DateTime startedAt;
  final DateTime endedAt;

  /// Oyunlarda doğru / yanlış cevap sayısı.
  final int correct;
  final int wrong;

  Duration get duration => endedAt.difference(startedAt);

  Map<String, dynamic> toMap() => {
    'childId': childId,
    'activity': activity.name,
    'startedAt': startedAt.millisecondsSinceEpoch,
    'endedAt': endedAt.millisecondsSinceEpoch,
    'correct': correct,
    'wrong': wrong,
  };

  factory ActivitySession.fromMap(String id, Map<String, dynamic> map) {
    return ActivitySession(
      id: id,
      childId: map['childId'] as String,
      activity: ActivityType.tryParse(map['activity'] as String)!,
      startedAt: DateTime.fromMillisecondsSinceEpoch(map['startedAt'] as int),
      endedAt: DateTime.fromMillisecondsSinceEpoch(map['endedAt'] as int),
      correct: map['correct'] as int? ?? 0,
      wrong: map['wrong'] as int? ?? 0,
    );
  }
}
