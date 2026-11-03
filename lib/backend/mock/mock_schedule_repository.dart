import 'package:otizm_destek/backend/models/schedule_item.dart';
import 'package:otizm_destek/backend/repositories/schedule_repository.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

import 'mock_database.dart';

class MockScheduleRepository implements ScheduleRepository {
  MockScheduleRepository(this._db);

  final MockDatabase _db;

  @override
  Stream<List<ScheduleItem>> watchSchedule(String childId) => _db.watch(
    () => [..._items(childId)]..sort((a, b) => a.order.compareTo(b.order)),
  );

  @override
  Future<void> addItem(
    String childId, {
    required String title,
    required String emoji,
    String? timeLabel,
  }) async {
    final items = _items(childId);
    final nextOrder = items.isEmpty
        ? 0
        : items.map((i) => i.order).reduce((a, b) => a > b ? a : b) + 1;
    _save(childId, [
      ...items,
      ScheduleItem(
        id: IdGenerator.id('step'),
        title: title.trim(),
        emoji: emoji,
        order: nextOrder,
        timeLabel: timeLabel,
      ),
    ]);
  }

  @override
  Future<void> removeItem(String childId, String itemId) async {
    _save(childId, [
      for (final item in _items(childId))
        if (item.id != itemId) item,
    ]);
  }

  @override
  Future<void> setDone(
    String childId,
    String itemId, {
    required bool done,
  }) async {
    _save(childId, [
      for (final item in _items(childId))
        item.id == itemId ? item.copyWith(done: done) : item,
    ]);
  }

  @override
  Future<void> resetDay(String childId) async {
    _save(childId, [
      for (final item in _items(childId)) item.copyWith(done: false),
    ]);
  }

  List<ScheduleItem> _items(String childId) =>
      _db.schedules[childId] ?? const [];

  void _save(String childId, List<ScheduleItem> items) {
    _db.schedules[childId] = items;
    _db.notifyChanged();
  }
}
