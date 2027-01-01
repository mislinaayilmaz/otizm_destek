import 'package:otizm_destek/l10n/app_strings.dart';

/// Oyunlar bölümündeki oyunlar.
///
/// Her oyun tek bir beceriye odaklanır; kurallar basit, turlar kısa (5 tur),
/// yanlış cevapta ceza yoktur.
enum GameKind {
  match('🧩'),
  colors('🎨'),
  emotions('😊'),
  counting('🔢'),
  sequence('👣'),
  memory('🃏');

  const GameKind(this.emoji);

  final String emoji;

  String title(AppStrings strings) => switch (this) {
    match => strings.gameMatch,
    colors => strings.gameColors,
    emotions => strings.gameEmotions,
    counting => strings.gameCounting,
    sequence => strings.gameSequence,
    memory => strings.gameMemory,
  };

  /// Oyuna girerken sesli okunan kısa yönerge.
  String instruction(AppStrings strings) => switch (this) {
    match => strings.gameMatchHint,
    colors => strings.gameColorsHint,
    emotions => strings.gameEmotionsHint,
    counting => strings.gameCountingHint,
    sequence => strings.gameSequenceHint,
    memory => strings.gameMemoryHint,
  };

  /// Ebeveyn raporlarında ve oyun kartında görünen beceri.
  String skill(AppStrings strings) => switch (this) {
    match => strings.gameMatchSkill,
    colors => strings.gameColorsSkill,
    emotions => strings.gameEmotionsSkill,
    counting => strings.gameCountingSkill,
    sequence => strings.gameSequenceSkill,
    memory => strings.gameMemorySkill,
  };

  static GameKind? tryParse(String? name) {
    for (final kind in values) {
      if (kind.name == name) return kind;
    }
    return null;
  }
}

/// Bir oyunda kaç tur oynanacağı.
const roundsPerGame = 5;
