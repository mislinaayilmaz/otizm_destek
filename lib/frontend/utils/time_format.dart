import 'package:otizm_destek/l10n/app_strings.dart';

/// Her dilde aynı yazılan saatler ve süreler.
abstract final class TimeFormat {
  /// "08:05"
  static String hourMinute(DateTime time) =>
      '${_two(time.hour)}:${_two(time.minute)}';

  /// "08:05:09"
  static String hourMinuteSecond(DateTime time) =>
      '${hourMinute(time)}:${_two(time.second)}';

  /// Video ve ses süreleri: "0:07", "1:42"
  static String clock(Duration d) => '${d.inMinutes}:${_two(d.inSeconds % 60)}';

  static String _two(int n) => n.toString().padLeft(2, '0');
}

/// Uygulamanın dilinde kısa tarih ve süreler: `context.strings.ago(time)`.
extension TimeTexts on AppStrings {
  /// "az önce", "5 dk önce", "2 sa önce", "3 gün önce"
  String ago(DateTime time, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inMinutes < 1) return timeJustNow;
    if (diff.inHours < 1) return timeMinutesAgo(diff.inMinutes);
    if (diff.inDays < 1) return timeHoursAgo(diff.inHours);
    return timeDaysAgo(diff.inDays);
  }

  /// "1 sa 15 dk", "40 dk"
  String duration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    if (hours == 0) return minutesShort(minutes);
    return minutes == 0 ? timeHours(hours) : timeHoursMinutes(hours, minutes);
  }

  /// Kısa oturumlar için saniyeli süre: "16 sn", "1 dk 20 sn", "12 dk"
  String precise(Duration d) {
    if (d.inMinutes >= 10) return duration(d);
    final seconds = d.inSeconds % 60;
    if (d.inMinutes == 0) return timeSeconds(seconds);
    return seconds == 0
        ? minutesShort(d.inMinutes)
        : timeMinutesSeconds(d.inMinutes, seconds);
  }

  /// "Bugün", "Dün" ya da "3 Kas"
  String day(DateTime time, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final date = DateTime(time.year, time.month, time.day);
    final diff = DateTime(today.year, today.month, today.day).difference(date);
    if (diff.inDays == 0) return this.today;
    if (diff.inDays == 1) return yesterday;
    return dayAndMonth(time.day, monthNames.split(' ')[time.month - 1]);
  }
}
