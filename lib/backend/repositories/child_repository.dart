import 'package:otizm_destek/backend/models/models.dart';

/// Çocuk profilleri, ayarları ve anlık durumları.
abstract class ChildRepository {
  Stream<List<ChildProfile>> watchChildren(String parentId);

  Stream<ChildProfile?> watchChild(String childId);

  Future<ChildProfile> addChild({
    required String parentId,
    required String name,
    required int age,
    required String avatar,
    List<String> interests,
  });

  Future<void> updateSettings(String childId, ChildSettings settings);

  /// İnternet yokken çocuğun arayacağı numara (E.164).
  Future<void> updateHelpPhone(String childId, String phone);

  /// Bu cihazı eşleştirme koduna ait çocuğa bağlar.
  ///
  /// Başarılıysa çocuğun kimliğini, kod yanlışsa `null` döner.
  Future<String?> pairDevice(String code);

  // --- Anlık durum (çocuk cihazı yazar, ebeveyn okur) ---

  Stream<ChildStatus> watchStatus(String childId);

  Future<void> setCurrentActivity(String childId, ActivityType? activity);

  /// Çocuk cihazının ölçtüğü konum; [accuracyM] ölçümün kesinliği (metre).
  Future<void> updateLocation(
    String childId,
    double latitude,
    double longitude, {
    double? accuracyM,
  });

  /// Çocuk cihazının konum izni durumu; ebeveyn Konum sekmesinde görür.
  Future<void> reportLocationState(
    String childId, {
    required LocationAccess access,
    required bool? precise,
    required bool sharedPhone,
  });

  Future<void> addStars(String childId, int count);
}
