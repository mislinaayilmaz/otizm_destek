/// Çocuk modundaki ana bölümler.
///
/// Enum adı aynı zamanda bölümün adres parçasıdır (`/child/<name>`),
/// bu yüzden yeniden adlandırırken router'ı da kontrol edin.
/// Ana ekranda bu sırayla görünürler; sıra çocuk için öngörülebilir kalsın diye sabittir.
enum ActivityType {
  companion('Konuşalım', '☁️'),
  games('Oyunlar', '🧩'),
  videos('Videolar', '🎬'),
  schedule('Günüm', '📅'),
  communication('Kartlar', '💬'),
  walkie('Telsiz', '📻'),
  calm('Sakinleş', '🫧');

  const ActivityType(this.label, this.emoji);

  final String label;
  final String emoji;

  /// Ana ekranda kart olarak gösterilenler; sakinleşme her ekranın altındaki
  /// sabit çubukta durduğu için ayrıca kart olarak gösterilmez.
  static const homeTiles = [
    companion,
    games,
    videos,
    schedule,
    communication,
    walkie,
  ];

  /// Kayıtlı bir adı çözer. İlk sürümün adları yeni karşılıklarına çevrilir;
  /// tanınmayan ad `null` döner (kayıt atlanır, ekran çökmez).
  static ActivityType? tryParse(String? name) {
    for (final type in values) {
      if (type.name == name) return type;
    }
    return _legacyNames[name];
  }

  /// İlk sürümde (v1) "Eşleştirme" ve "Duygular" ayrı bölümlerdi.
  static const _legacyNames = {'matching': games, 'emotions': companion};

  /// v1'de olmayan bölümler; eski ayarlarda hiç yer almadıkları için açık sayılır.
  static const addedInV2 = {companion, games, videos, walkie};
}
