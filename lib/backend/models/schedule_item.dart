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

  /// Gün içindeki sırası (küçükten büyüğe).
  final int order;

  /// İsteğe bağlı saat etiketi (ör. "08:00").
  final String? timeLabel;

  final bool done;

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

  factory ScheduleItem.fromMap(String id, Map<String, dynamic> map) {
    return ScheduleItem(
      id: id,
      title: map['title'] as String,
      emoji: map['emoji'] as String,
      order: map['order'] as int,
      timeLabel: map['timeLabel'] as String?,
      done: map['done'] as bool? ?? false,
    );
  }
}
