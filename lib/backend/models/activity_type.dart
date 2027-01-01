import 'package:otizm_destek/l10n/app_strings.dart';

/// Çocuk modundaki ana bölümler.
///
/// Enum adı aynı zamanda bölümün adres parçasıdır (`/child/<name>`),
/// bu yüzden yeniden adlandırırken router'ı da kontrol edin.
/// Ana ekranda bu sırayla görünürler; sıra çocuk için öngörülebilir kalsın diye sabittir.
enum ActivityType {
  companion('☁️'),
  games('🧩'),
  videos('🎬'),
  schedule('📅'),
  communication('💬'),
  walkie('📻'),
  calm('🫧');

  const ActivityType(this.emoji);

  final String emoji;

  /// Çocuğun ve ebeveynin gördüğü adı.
  String label(AppStrings strings) => switch (this) {
    companion => strings.sectionCompanion,
    games => strings.sectionGames,
    videos => strings.sectionVideos,
    schedule => strings.sectionSchedule,
    communication => strings.sectionCards,
    walkie => strings.walkie,
    calm => strings.sectionCalm,
  };

  /// Ana ekranda kart olarak gösterilenler (en fazla 6). Sakinleş'e Yardım'dan,
  /// Bulut'tan ve mola ekranından gidilir.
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
