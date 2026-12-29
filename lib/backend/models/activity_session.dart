import 'package:otizm_destek/backend/utils/read_map.dart';

import 'activity_type.dart';
import 'mistake.dart';

/// Çocuğun bir etkinlikte geçirdiği tek oturum; ebeveyn raporları bundan üretilir.
class ActivitySession {
  const ActivitySession({
    required this.id,
    required this.childId,
    required this.activity,
    required this.startedAt,
    required this.endedAt,
    this.item,
    this.correct = 0,
    this.wrong = 0,
    this.tries = 0,
    this.completed = 0,
    this.mistakes = const [],
  });

  final String id;
  final String childId;
  final ActivityType activity;
  final DateTime startedAt;
  final DateTime endedAt;

  /// Bölümün içinde ne açıldı: oyunun (`GameKind.name`) veya videonun kimliği.
  /// Eski sürümün kayıtlarında yazmaz.
  final String? item;

  /// Oyunlarda doğru / yanlış cevap sayısı.
  final int correct;
  final int wrong;

  /// Hafıza: açılan kart çifti sayısı. Eşi olmayan kart yanlış sayılmaz;
  /// oyun zaten açıp aklında tutarak oynanır.
  final int tries;

  /// Oyun kaç kez sonuna kadar oynandı; 0 ise yarıda bırakıldı.
  final int completed;

  final List<Mistake> mistakes;

  Duration get duration => endedAt.difference(startedAt);

  Map<String, dynamic> toMap() => {
    'childId': childId,
    'activity': activity.name,
    'startedAt': startedAt.millisecondsSinceEpoch,
    'endedAt': endedAt.millisecondsSinceEpoch,
    'correct': correct,
    'wrong': wrong,
    'item': ?item,
    if (tries > 0) 'tries': tries,
    if (completed > 0) 'completed': completed,
    if (mistakes.isNotEmpty)
      'mistakes': [for (final mistake in mistakes) mistake.toMap()],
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
      item: map.read<String>('item'),
      tries: map.read<int>('tries') ?? 0,
      completed: map.read<int>('completed') ?? 0,
      mistakes: [
        for (final entry in map.read<List<dynamic>>('mistakes') ?? const [])
          if (entry is Map)
            ?Mistake.tryFromMap(Map<String, dynamic>.from(entry)),
      ],
    );
  }
}
