import 'package:otizm_destek/backend/models/schedule_item.dart';
import 'package:otizm_destek/backend/repositories/schedule_repository.dart';

import 'firestore_refs.dart';

class FirestoreScheduleRepository implements ScheduleRepository {
  FirestoreScheduleRepository(this._refs);

  final FirestoreRefs _refs;

  @override
  Stream<List<ScheduleItem>> watchSchedule(String childId) => _refs
      .schedule(childId)
      .orderBy('order')
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            ?ScheduleItem.tryFromMap(doc.id, doc.data()),
        ],
      );

  @override
  Future<void> addItem(
    String childId, {
    required String title,
    required String emoji,
    String? timeLabel,
  }) async {
    final last = await _refs
        .schedule(childId)
        .orderBy('order', descending: true)
        .limit(1)
        .get();
    final nextOrder = last.docs.isEmpty
        ? 0
        : (last.docs.first.data()['order'] as int) + 1;

    await _refs
        .schedule(childId)
        .add(
          ScheduleItem(
            id: '', // Firestore belge kimliğini kendisi üretir.
            title: title.trim(),
            emoji: emoji,
            order: nextOrder,
            timeLabel: timeLabel,
          ).toMap(),
        );
  }

  @override
  Future<void> removeItem(String childId, String itemId) =>
      _refs.schedule(childId).doc(itemId).delete();

  @override
  Future<void> setDone(String childId, String itemId, {required bool done}) =>
      _refs.schedule(childId).doc(itemId).update({'done': done});

  @override
  Future<void> resetDay(String childId) async {
    final items = await _refs.schedule(childId).get();
    final batch = _refs.schedule(childId).firestore.batch();
    for (final doc in items.docs) {
      batch.update(doc.reference, {'done': false});
    }
    await batch.commit();
  }
}
