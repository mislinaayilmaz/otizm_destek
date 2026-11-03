import 'package:otizm_destek/backend/models/educational_video.dart';

/// Uygulamayla gelen eğitici videolar.
///
/// Videolar `tools/videos/generate_videos.py` ile üretilir: sakin pastel
/// sahneler, büyük resimler, altyazı ve yavaş Türkçe anlatım. Süreler
/// üretim sonrası güncellenir.
const videoCatalog = [
  EducationalVideo(
    id: 'el_yikama',
    title: 'Ellerimizi Yıkayalım',
    summary: 'El yıkamanın adımlarını sırayla öğrenelim.',
    emoji: '🧼',
    skill: 'Öz bakım',
    duration: Duration(seconds: 39),
  ),
  EducationalVideo(
    id: 'dis_fircalama',
    title: 'Dişlerimizi Fırçalayalım',
    summary: 'Diş fırçalamayı adım adım yapalım.',
    emoji: '🪥',
    skill: 'Öz bakım',
    duration: Duration(seconds: 33),
  ),
  EducationalVideo(
    id: 'duygular',
    title: 'Duygularımızı Tanıyalım',
    summary: 'Mutlu, üzgün, kızgın, korkmuş ve sakin yüzleri tanıyalım.',
    emoji: '😊',
    skill: 'Duygular',
    duration: Duration(seconds: 42),
  ),
  EducationalVideo(
    id: 'nefes',
    title: 'Birlikte Nefes Alalım',
    summary: 'Yavaş nefesle sakinleşmeyi öğrenelim.',
    emoji: '🫧',
    skill: 'Sakinleşme',
    duration: Duration(seconds: 44),
  ),
  EducationalVideo(
    id: 'merhaba',
    title: 'Merhaba Demek',
    summary: 'Biriyle karşılaşınca nasıl selam verebiliriz?',
    emoji: '👋',
    skill: 'Sosyal beceri',
    duration: Duration(seconds: 27),
  ),
];

EducationalVideo? videoById(String id) {
  for (final video in videoCatalog) {
    if (video.id == id) return video;
  }
  return null;
}
