import 'package:otizm_destek/l10n/app_strings.dart';

import 'activity_type.dart';

/// Bulut'un önerebileceği eylemler (ekranda büyük düğme olur).
enum CompanionAction {
  breathe('🫧'),
  games('🧩', ActivityType.games),
  videos('🎬', ActivityType.videos),
  talkToParent('📻', ActivityType.walkie),
  askForHelp('🆘');

  const CompanionAction(this.emoji, [this.section]);

  final String emoji;

  /// Eylemin açtığı bölüm; sohbetin içinde kalan eylemlerde `null`.
  final ActivityType? section;

  String label(AppStrings strings) => switch (this) {
    breathe => strings.breatheTogether,
    games => strings.actionGames,
    videos => strings.actionVideos,
    talkToParent => strings.actionTalkToFamily,
    askForHelp => strings.actionHelp,
  };
}
