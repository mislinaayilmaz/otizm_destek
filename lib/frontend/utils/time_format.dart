/// Tarih ve süreleri Türkçe, kısa biçimde yazar.
abstract final class TimeFormat {
  /// "az önce", "5 dk önce", "2 sa önce", "3 gün önce"
  static String ago(DateTime time, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inMinutes < 1) return 'az önce';
    if (diff.inHours < 1) return '${diff.inMinutes} dk önce';
    if (diff.inDays < 1) return '${diff.inHours} sa önce';
    return '${diff.inDays} gün önce';
  }

  /// "08:05"
  static String hourMinute(DateTime time) =>
      '${_two(time.hour)}:${_two(time.minute)}';

  /// "1 sa 15 dk", "40 dk"
  static String duration(Duration d) {
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    if (hours == 0) return '$minutes dk';
    return minutes == 0 ? '$hours sa' : '$hours sa $minutes dk';
  }

  /// Kısa oturumlar için saniyeli süre: "16 sn", "1 dk 20 sn", "12 dk"
  static String precise(Duration d) {
    if (d.inMinutes >= 10) return duration(d);
    final seconds = d.inSeconds % 60;
    if (d.inMinutes == 0) return '$seconds sn';
    return seconds == 0 ? '${d.inMinutes} dk' : '${d.inMinutes} dk $seconds sn';
  }

  /// "08:05:09"
  static String hourMinuteSecond(DateTime time) =>
      '${hourMinute(time)}:${_two(time.second)}';

  /// Video ve ses süreleri: "0:07", "1:42"
  static String clock(Duration d) => '${d.inMinutes}:${_two(d.inSeconds % 60)}';

  /// "Bugün", "Dün" ya da "3 Kas"
  static String day(DateTime time, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final date = DateTime(time.year, time.month, time.day);
    final diff = DateTime(today.year, today.month, today.day).difference(date);
    if (diff.inDays == 0) return 'Bugün';
    if (diff.inDays == 1) return 'Dün';
    return '${time.day} ${_months[time.month - 1]}';
  }

  static const _months = [
    'Oca',
    'Şub',
    'Mar',
    'Nis',
    'May',
    'Haz',
    'Tem',
    'Ağu',
    'Eyl',
    'Eki',
    'Kas',
    'Ara',
  ];

  static String _two(int n) => n.toString().padLeft(2, '0');
}
