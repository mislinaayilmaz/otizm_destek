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

  /// Ad, yaş, resim ve ilgi alanları; ayarlara ve yerlere dokunmaz.
  Future<void> updateProfile(
    String childId, {
    required String name,
    required int age,
    required String avatar,
    required List<String> interests,
  });

  Future<void> updateSettings(String childId, ChildSettings settings);

  /// Haritada kaydedilen yerlerin tamamını yazar.
  Future<void> updatePlaces(String childId, List<SavedPlace> places);

  /// İnternet yokken çocuğun arayacağı numara (E.164).
  Future<void> updateHelpPhone(String childId, String phone);

  // --- Eşleştirme ---

  /// Ebeveyn: çocuğun telefonuna girilecek kısa süreli, tek kullanımlık kod.
  Future<PairingCode> createPairingCode(String childId);

  /// Çocuğun telefonu: bağlanmak için ebeveynin onayını ister. Kod yanlış,
  /// süresi dolmuş veya kullanılmışsa `null` döner.
  Future<PairingRequest?> requestPairing(String code);

  /// Çocuğun telefonu: kendi isteğinin durumu.
  Stream<PairingState> watchPairing(String childId);

  /// Ebeveyn: bağlı ve onay bekleyen telefonlar.
  Stream<List<ChildDevice>> watchDevices(String childId);

  Future<void> approveDevice(String childId, String deviceId);

  /// Ebeveyn isteği reddeder veya telefonu kaldırır; çocuğun telefonu
  /// isteğinden vazgeçer ([deviceId] verilmezse bu telefon).
  Future<void> removeDevice(String childId, [String? deviceId]);

  // --- Anlık durum (çocuk cihazı yazar, ebeveyn okur) ---

  Stream<ChildStatus> watchStatus(String childId);

  Future<void> setCurrentActivity(String childId, ActivityType? activity);

  /// Çocuk cihazının ölçtüğü konum; [accuracyM] ölçümün kesinliği (metre).
  /// Yeni bir olay varsa son olayların tamamı [placeEvents] ile gelir.
  Future<void> updateLocation(
    String childId,
    double latitude,
    double longitude, {
    double? accuracyM,
    List<PlaceEvent>? placeEvents,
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
