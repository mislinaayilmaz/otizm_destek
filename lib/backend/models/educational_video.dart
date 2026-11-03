/// Uygulamayla birlikte gelen eğitici video.
///
/// Videolar `tools/videos/generate_videos.py` ile üretilir ve
/// `assets/videos/` altında uygulamaya gömülüdür; internet gerekmez.
class EducationalVideo {
  const EducationalVideo({
    required this.id,
    required this.title,
    required this.summary,
    required this.emoji,
    required this.skill,
    required this.duration,
  });

  final String id;
  final String title;

  /// Ebeveyn ve çocuk için tek cümlelik açıklama.
  final String summary;
  final String emoji;

  /// Desteklediği beceri (ör. "Öz bakım", "Duygular").
  final String skill;
  final Duration duration;

  String get videoAsset => 'assets/videos/$id.mp4';
  String get thumbnailAsset => 'assets/videos/thumbs/$id.jpg';
}
