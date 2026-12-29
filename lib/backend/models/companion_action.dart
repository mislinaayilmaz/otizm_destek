import 'activity_type.dart';

/// Bulut'un önerebileceği eylemler (ekranda büyük düğme olur).
enum CompanionAction {
  breathe('Birlikte nefes alalım', '🫧'),
  games('Oyun oynayalım', '🧩', ActivityType.games),
  videos('Video izleyelim', '🎬', ActivityType.videos),
  talkToParent('Ailemle konuşayım', '📻', ActivityType.walkie),
  askForHelp('Yardım iste', '🆘');

  const CompanionAction(this.label, this.emoji, [this.section]);

  final String label;
  final String emoji;

  /// Eylemin açtığı bölüm; sohbetin içinde kalan eylemlerde `null`.
  final ActivityType? section;
}
