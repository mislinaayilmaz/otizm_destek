import 'package:otizm_destek/backend/utils/read_map.dart';

/// Görsel günlük programdaki bir adım (ör. "Dişlerini fırçala").
class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.title,
    required this.emoji,
    required this.order,
    this.timeLabel,
    this.done = false,
  });

  final String id;
  final String title;

  /// Adımın resmi; şimdilik emoji, ileride piktogram görseli.
  final String emoji;

  /// Eklenme sırası. Ekrandaki sıra için: [inDayOrder].
  final int order;

  /// İsteğe bağlı saat etiketi (ör. "08:00").
  final String? timeLabel;

  final bool done;

  /// Saati olanlar saat sırasında, olmayanlar eklendiği sırayla sonda.
  static List<ScheduleItem> inDayOrder(Iterable<ScheduleItem> items) =>
      [...items]..sort((a, b) {
        final byTime = a._minute.compareTo(b._minute);
        return byTime != 0 ? byTime : a.order.compareTo(b.order);
      });

  static final _clock = RegExp(r'^(\d{1,2})[:.](\d{2})$');

  /// Gece yarısından beri dakika; saati olmayan adım günün sonunda sayılır.
  int get _minute {
    final match = _clock.firstMatch(timeLabel?.trim() ?? '');
    if (match == null) return 24 * 60;
    return int.parse(match[1]!) * 60 + int.parse(match[2]!);
  }

  ScheduleItem copyWith({bool? done, int? order}) {
    return ScheduleItem(
      id: id,
      title: title,
      emoji: emoji,
      order: order ?? this.order,
      timeLabel: timeLabel,
      done: done ?? this.done,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'emoji': emoji,
    'order': order,
    'timeLabel': timeLabel,
    'done': done,
  };

  /// Adı okunamayan adım için `null`.
  static ScheduleItem? tryFromMap(String id, Map<String, dynamic> map) {
    final title = map.read<String>('title');
    if (title == null) return null;
    return ScheduleItem(
      id: id,
      title: title,
      emoji: map.read<String>('emoji') ?? '',
      order: map.read<int>('order') ?? 0,
      timeLabel: map.read<String>('timeLabel'),
      done: map.read<bool>('done') ?? false,
    );
  }
}
