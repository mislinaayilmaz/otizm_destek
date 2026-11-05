import 'package:otizm_destek/backend/models/activity_session.dart';
import 'package:otizm_destek/backend/models/emotion.dart';
import 'package:otizm_destek/backend/repositories/activity_repository.dart';

import 'firestore_refs.dart';

class FirestoreActivityRepository implements ActivityRepository {
  FirestoreActivityRepository(this._refs);

  /// Raporlar son 7 güne baktığı için daha eski kayıtların hepsini indirmeye gerek yok.
  static const _historyLimit = 500;

  final FirestoreRefs _refs;

  @override
  Future<void> logSession(ActivitySession session) =>
      _refs.sessions(session.childId).add(session.toMap());

  @override
  Stream<List<ActivitySession>> watchSessions(String childId) => _refs
      .sessions(childId)
      .orderBy('startedAt', descending: true)
      .limit(_historyLimit)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            ?ActivitySession.tryFromMap(doc.id, doc.data()),
        ],
      );

  @override
  Future<void> logEmotion(EmotionEntry entry) =>
      _refs.emotions(entry.childId).add(entry.toMap());

  @override
  Stream<List<EmotionEntry>> watchEmotions(String childId) => _refs
      .emotions(childId)
      .orderBy('at', descending: true)
      .limit(_historyLimit)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            ?EmotionEntry.tryFromMap(doc.id, doc.data()),
        ],
      );
}
