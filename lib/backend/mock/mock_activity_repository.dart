import 'package:otizm_destek/backend/models/activity_session.dart';
import 'package:otizm_destek/backend/models/emotion.dart';
import 'package:otizm_destek/backend/repositories/activity_repository.dart';

import 'mock_database.dart';

class MockActivityRepository implements ActivityRepository {
  MockActivityRepository(this._db);

  final MockDatabase _db;

  @override
  Future<void> logSession(ActivitySession session) async {
    _db.sessions.putIfAbsent(session.childId, () => []).add(session);
    _db.notifyChanged();
  }

  @override
  Stream<List<ActivitySession>> watchSessions(String childId) => _db.watch(
    () =>
        [...?_db.sessions[childId]]
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt)),
  );

  @override
  Future<void> logEmotion(EmotionEntry entry) async {
    _db.emotions.putIfAbsent(entry.childId, () => []).add(entry);
    _db.notifyChanged();
  }

  @override
  Stream<List<EmotionEntry>> watchEmotions(String childId) => _db.watch(
    () => [...?_db.emotions[childId]]..sort((a, b) => b.at.compareTo(a.at)),
  );
}
