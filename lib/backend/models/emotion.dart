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

  /// Okunamayan kayıt için `null` (tanınmayan duygu, eksik alan).
  static EmotionEntry? tryFromMap(String id, Map<String, dynamic> map) {
    final emotion = Emotion.values.asNameMap()[map['emotion']];
    if (emotion == null || map['at'] is! int || map['childId'] is! String) {
      return null;
    }
    return EmotionEntry(
      id: id,
      childId: map['childId'] as String,
      emotion: emotion,
      at: DateTime.fromMillisecondsSinceEpoch(map['at'] as int),
    );
  }
}
