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

  static String _two(int n) => n.toString().padLeft(2, '0');
}
