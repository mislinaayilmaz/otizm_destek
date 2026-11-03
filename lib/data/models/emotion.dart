enum Emotion {
  happy('Mutlu', '😊'),
  calm('Sakin', '😌'),
  sad('Üzgün', '😢'),
  angry('Kızgın', '😠'),
  scared('Korkmuş', '😨'),
  tired('Yorgun', '😴');

  const Emotion(this.label, this.emoji);

  final String label;
  final String emoji;

  /// Sakinleşme köşesinin önerileceği duygular.
  bool get needsSupport => this == sad || this == angry || this == scared;
}

/// Duygu günlüğündeki bir kayıt ("Bugün nasıl hissediyorsun?").
class EmotionEntry {
  const EmotionEntry({
    required this.id,
    required this.childId,
    required this.emotion,
    required this.at,
  });

  final String id;
  final String childId;
  final Emotion emotion;
  final DateTime at;

  Map<String, dynamic> toMap() => {
    'childId': childId,
    'emotion': emotion.name,
    'at': at.millisecondsSinceEpoch,
  };

  factory EmotionEntry.fromMap(String id, Map<String, dynamic> map) {
    return EmotionEntry(
      id: id,
      childId: map['childId'] as String,
      emotion: Emotion.values.byName(map['emotion'] as String),
      at: DateTime.fromMillisecondsSinceEpoch(map['at'] as int),
    );
  }
}
