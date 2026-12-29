import 'package:otizm_destek/backend/models/activity_type.dart';
import 'package:otizm_destek/backend/models/child_settings.dart';

enum ScreenTimeStatus { allowed, limitReached, outsideAllowedHours }

/// Ebeveynin koyduğu süre ve saat kısıtlamalarını uygular.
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

  static ScreenTimeStatus evaluate({
    required ChildSettings settings,
    required DateTime now,
    required int usedMinutesToday,
  }) {
    final hour = now.hour;
    if (hour < settings.allowedFromHour || hour >= settings.allowedToHour) {
      return ScreenTimeStatus.outsideAllowedHours;
    }
    final limit = settings.dailyLimitMinutes;
    if (limit != null && usedMinutesToday >= limit) {
      return ScreenTimeStatus.limitReached;
    }
    return ScreenTimeStatus.allowed;
  }
}
