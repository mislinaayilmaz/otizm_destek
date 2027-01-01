import 'package:otizm_destek/backend/logic/games/game_kind.dart';
import 'package:otizm_destek/backend/models/activity_type.dart';
import 'package:otizm_destek/backend/models/emotion.dart';

/// Uygulamadaki tüm adresler tek yerde.
abstract final class Routes {
  /// İlk ekran: "Çocuk mu, ebeveyn mi?"
  static const welcome = '/welcome';

  // --- Ebeveyn ---
  static const login = '/login';
  static const register = '/register';

  /// Face ID / PIN ile ebeveyn alanının kilidi.
  static const parentLock = '/parent-lock';

  // Alt menü sekmeleri.
  static const parentHome = '/parent';
  static const parentLocation = '/parent/location';
  static const parentWalkie = '/parent/walkie';
  static const parentSettings = '/parent/settings';
  static const parentProfile = '/parent/profile';

  // Sekmelerin üstüne açılan sayfalar.
  static const addChild = '/parent/add-child';
  static String childEdit(String childId) => '/parent/child/$childId/edit';
  static String childRestrictions(String childId) =>
      '/parent/child/$childId/restrictions';
  static String childSchedule(String childId) =>
      '/parent/child/$childId/schedule';
  static String childReports(String childId) =>
      '/parent/child/$childId/reports';

  static String childDirections(String childId) =>
      '/parent/child/$childId/directions';

  /// Yeni yer; [placeId] verilirse o yer düzenlenir.
  static String childPlace(String childId, {String? placeId}) =>
      '/parent/child/$childId/place${placeId == null ? '' : '?id=$placeId'}';

  // --- Çocuk ---
  static const pair = '/pair';
  static const childHome = '/child';
  static const childHelp = '/child/help';

  /// Ayrı çocuk cihazında eşleşmeden sonra bir kez: konum izni (ebeveyn için).
  static const childLocationSetup = '/child/setup/location';

  static String childActivity(ActivityType type) => '$childHome/${type.name}';

  /// Adresin ait olduğu bölüm (`/child/games/match` → Oyunlar); yoksa `null`.
  static ActivityType? sectionOf(String location) {
    for (final type in ActivityType.values) {
      final root = childActivity(type);
      if (location == root || location.startsWith('$root/')) return type;
    }
    return null;
  }

  /// Bulut ile sohbet; [mood] "Modunu seç"te seçilen duygu.
  static String companion({Emotion? mood}) =>
      '${childActivity(ActivityType.companion)}'
      '${mood == null ? '' : '?mood=${mood.name}'}';

  static String game(GameKind kind) =>
      '${childActivity(ActivityType.games)}/${kind.name}';

  static String video(String videoId) =>
      '${childActivity(ActivityType.videos)}/$videoId';
}
