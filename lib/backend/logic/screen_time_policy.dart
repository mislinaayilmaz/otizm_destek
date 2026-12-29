import 'package:otizm_destek/backend/models/activity_type.dart';
import 'package:otizm_destek/backend/models/child_settings.dart';

enum ScreenTimeStatus {
  allowed,
  limitReached,
  outsideAllowedHours,

  /// Çocuk, ebeveynin "dışarıdayken kilitle" dediği yerin dışında.
  outsidePlaces,
}

/// Ebeveynin koyduğu süre, saat ve yer kısıtlamalarını uygular.
///
/// Arayüzden bağımsız, saf bir fonksiyondur; bu sayede kolayca test edilir.
abstract final class ScreenTimePolicy {
  /// Süre dolsa da saat geçse de kapanmayan bölümler: çocuk ailesine
  /// ulaşabilmeli, derdini anlatabilmeli, gününü görebilmeli ve
  /// sakinleşebilmeli. Yardım zaten her zaman açıktır.
  static const alwaysOpen = [
    ActivityType.schedule,
    ActivityType.communication,
    ActivityType.walkie,
    ActivityType.calm,
  ];

  /// Günlük sınıra sayılan bölümler. Yardım, aileyle konuşma, kartlar,
  /// günlük program ve sakinleşme çocuğun süresinden yemez.
  static const counted = {
    ActivityType.games,
    ActivityType.videos,
    ActivityType.companion,
  };

  /// Ebeveynin ayarları henüz bilinmiyorken (ilk açılış, internet yok) geçerli
  /// ayarlar: kapalı bir bölüm yanlışlıkla açılmasın.
  static final untilKnown = ChildSettings(enabledActivities: {...alwaysOpen});

  /// Ebeveynin kapattığı bölüm mü? Telsiz ve Sakinleş sayılmaz: Telsiz
  /// kapalıyken ana ekranda görünmez, ama aile çağırınca ve Yardım'dan açılır.
  static bool isClosed(ActivityType? section, ChildSettings settings) =>
      section != null &&
      section != ActivityType.walkie &&
      section != ActivityType.calm &&
      !settings.enabledActivities.contains(section);

  static ScreenTimeStatus evaluate({
    required ChildSettings settings,
    required DateTime now,
    required int usedMinutesToday,
    bool lockedOutside = false,
  }) {
    final hour = now.hour;
    if (hour < settings.allowedFromHour || hour >= settings.allowedToHour) {
      return ScreenTimeStatus.outsideAllowedHours;
    }
    final limit = settings.dailyLimitMinutes;
    if (limit != null && usedMinutesToday >= limit) {
      return ScreenTimeStatus.limitReached;
    }
    if (lockedOutside) return ScreenTimeStatus.outsidePlaces;
    return ScreenTimeStatus.allowed;
  }
}
