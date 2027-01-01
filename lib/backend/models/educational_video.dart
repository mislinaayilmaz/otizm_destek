import 'package:otizm_destek/l10n/app_strings.dart';

/// Uygulamayla birlikte gelen eğitici video.
///
/// Videolar `tools/videos/generate_videos.py` ile üretilir ve
/// `assets/videos/<dil>/` altında uygulamaya gömülüdür; internet gerekmez.
class EducationalVideo {
  const EducationalVideo(this.id, this.emoji, {required this.seconds});

  final String id;
  final String emoji;

  /// Dile göre uzunluğu, saniye.
  final Map<String, int> seconds;

  String title(AppStrings strings) => switch (id) {
    'el_yikama' => strings.videoHands,
    'dis_fircalama' => strings.videoTeeth,
    'duygular' => strings.videoFeelings,
    'nefes' => strings.videoBreathing,
    _ => strings.videoHello,
  };

  /// Desteklediği beceri ("Öz bakım", "Duygular").
  String skill(AppStrings strings) => switch (id) {
    'el_yikama' || 'dis_fircalama' => strings.skillSelfCare,
    'duygular' => strings.gameEmotions,
    'nefes' => strings.skillCalming,
    _ => strings.skillSocial,
  };

  /// Oynatıcının altında yazan tek cümle.
  String summary(AppStrings strings) => switch (id) {
    'el_yikama' => strings.videoHandsAbout,
    'dis_fircalama' => strings.videoTeethAbout,
    'duygular' => strings.videoFeelingsAbout,
    'nefes' => strings.videoBreathingAbout,
    _ => strings.videoHelloAbout,
  };

  Duration duration(AppStrings strings) =>
      Duration(seconds: seconds[strings.localeName] ?? 0);

  String videoAsset(AppStrings strings) =>
      'assets/videos/${strings.localeName}/$id.mp4';
  String thumbnailAsset(AppStrings strings) =>
      'assets/videos/${strings.localeName}/$id.jpg';
}
