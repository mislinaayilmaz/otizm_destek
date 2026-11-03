import 'package:otizm_destek/backend/models/schedule_item.dart';

/// Çocuğun görsel günlük programı.
abstract class ScheduleRepository {
  /// Sıraya göre dizilmiş adımlar.
  Stream<List<ScheduleItem>> watchSchedule(String childId);

  Future<void> addItem(
    String childId, {
    required String title,
    required String emoji,
    String? timeLabel,
  });

  Future<void> removeItem(String childId, String itemId);

  Future<void> setDone(String childId, String itemId, {required bool done});

  /// Yeni gün için tüm adımları "yapılmadı" durumuna getirir.
  Future<void> resetDay(String childId);
}
