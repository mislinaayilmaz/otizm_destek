import 'package:otizm_destek/backend/content/video_catalog.dart';
import 'package:otizm_destek/backend/logic/games/game_kind.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

/// Bir oturumun raporda nasıl yazılacağı.
extension SessionText on ActivitySession {
  GameKind? get _game =>
      activity == ActivityType.games ? GameKind.tryParse(item) : null;

  EducationalVideo? get _video => activity == ActivityType.videos
      ? videoCatalog.where((video) => video.id == item).firstOrNull
      : null;

  String get emoji => _game?.emoji ?? _video?.emoji ?? activity.emoji;

  /// Oyunun veya videonun adı; yoksa bölümün adı.
  String title(AppStrings strings) =>
      _game?.title(strings) ??
      _video?.title(strings) ??
      activity.label(strings);

  /// Oyunun sonucu: "5 doğru, 1 yanlış · sonuna kadar oynadı".
  String? result(AppStrings strings) {
    if (activity != ActivityType.games) return null;
    if (_game == null) return strings.reportOldRecord;
    return [
      if (_game == GameKind.memory)
        strings.reportPairs(correct, tries)
      else
        strings.reportAnswers(correct, wrong),
      completed > 0 ? strings.reportFinished : strings.reportLeft,
    ].join(' · ');
  }
}

extension MistakeText on Mistake {
  String text(AppStrings strings) =>
      strings.reportMistake(question, picked, expected);
}
