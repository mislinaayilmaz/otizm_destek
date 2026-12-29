import 'package:otizm_destek/backend/utils/read_map.dart';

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

  /// Okunamayan (tanınmayan etkinlik, eksik alan) kayıt için `null`:
  /// tek bir bozuk kayıt raporların tamamını kilitlemesin.
  static ActivitySession? tryFromMap(String id, Map<String, dynamic> map) {
    final activity = ActivityType.tryParse(map.read<String>('activity'));
    if (activity == null ||
        map['startedAt'] is! int ||
        map['endedAt'] is! int ||
        map['childId'] is! String) {
      return null;
    }
    return ActivitySession(
      id: id,
      childId: map['childId'] as String,
      activity: activity,
      startedAt: DateTime.fromMillisecondsSinceEpoch(map['startedAt'] as int),
      endedAt: DateTime.fromMillisecondsSinceEpoch(map['endedAt'] as int),
      correct: map.read<int>('correct') ?? 0,
      wrong: map.read<int>('wrong') ?? 0,
    );
  }
}
