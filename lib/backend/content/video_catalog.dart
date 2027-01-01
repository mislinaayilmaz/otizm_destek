import 'package:otizm_destek/backend/models/educational_video.dart';

/// Uygulamayla gelen eğitici videolar.
///
/// Videolar `tools/videos/generate_videos.py` ile iki dilde üretilir: sakin
/// pastel sahneler, büyük resimler, altyazı ve yavaş anlatım. Süreler
/// (saniye) üretim sonrası güncellenir.
const videoCatalog = [
  EducationalVideo('el_yikama', '🧼', seconds: {'tr': 39, 'en': 37}),
  EducationalVideo('dis_fircalama', '🪥', seconds: {'tr': 33, 'en': 29}),
  EducationalVideo('duygular', '😊', seconds: {'tr': 42, 'en': 39}),
  EducationalVideo('nefes', '🫧', seconds: {'tr': 44, 'en': 44}),
  EducationalVideo('merhaba', '👋', seconds: {'tr': 27, 'en': 23}),
];

EducationalVideo? videoById(String? id) =>
    videoCatalog.where((video) => video.id == id).firstOrNull;
