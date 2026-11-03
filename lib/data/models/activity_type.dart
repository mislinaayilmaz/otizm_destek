/// Çocuk modundaki etkinlikler.
///
/// Enum adı aynı zamanda etkinliğin adres parçasıdır (`/child/<name>`),
/// bu yüzden yeniden adlandırırken router'ı da kontrol edin.
enum ActivityType {
  schedule('Günüm', '📅'),
  communication('Konuşma Kartları', '💬'),
  emotions('Duygular', '😊'),
  matching('Eşleştirme', '🧩'),
  calm('Sakinleşme', '🫧');

  const ActivityType(this.label, this.emoji);

  final String label;
  final String emoji;

  static ActivityType? tryParse(String? name) {
    for (final type in values) {
      if (type.name == name) return type;
    }
    return null;
  }
}
