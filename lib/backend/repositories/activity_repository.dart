import 'package:otizm_destek/backend/models/activity_session.dart';
import 'package:otizm_destek/backend/models/emotion.dart';

/// Etkinlik oturumları ve duygu günlüğü (ebeveyn raporlarının kaynağı).
abstract class ActivityRepository {
  Future<void> logSession(ActivitySession session);

  /// En yeni oturum en başta.
  Stream<List<ActivitySession>> watchSessions(String childId);

  Future<void> logEmotion(EmotionEntry entry);

  /// En yeni kayıt en başta.
  Stream<List<EmotionEntry>> watchEmotions(String childId);
}
