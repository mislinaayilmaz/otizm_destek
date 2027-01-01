import 'package:otizm_destek/backend/models/calm_scene.dart';

import 'calm_scenes_en.dart';
import 'calm_scenes_tr.dart';

/// Sakinleş'te Bulut'un söyledikleri: nefes, masallar ve küçük oyunlar.
///
/// İçerik hazırdır; her cümle `calm_scenes_tr.dart` ve `calm_scenes_en.dart`
/// dosyalarında yazar, iki dosyanın sahneleri aynıdır. Yazarken: kısa ve somut
/// cümleler, deyim yok, en fazla dört resim, korkutan veya yarım kalan olay
/// yok. Soru soran her sahne konuşmadan, dokunarak da cevaplanabilmelidir.
Map<String, CalmScene> calmScenesIn(String language) =>
    language == 'tr' ? calmScenesTr : calmScenesEn;

const calmMenu = 'menu';
const calmQuiet = 'sessiz';

/// Çocuk hiç konuşmazsa Bulut bunları sırayla kendisi anlatır.
const calmStories = ['masal_bulut', 'masal_kaplumbaga', 'masal_yildiz'];

/// Çocuğun sözüne göre `CalmGuide`'ın açtığı sahneler.
const calmEntryScenes = [
  calmQuiet,
  'yardim',
  'aile',
  'ihtiyac',
  'gurultu',
  'uzgun',
  'korkmus',
  'kizgin',
  'yorgun',
];
