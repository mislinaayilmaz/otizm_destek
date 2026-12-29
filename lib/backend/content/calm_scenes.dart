import 'package:otizm_destek/backend/models/calm_scene.dart';
import 'package:otizm_destek/backend/models/companion_action.dart';

/// Sakinleş'te Bulut'un söyledikleri: nefes, masallar ve küçük oyunlar.
///
/// İçerik hazırdır; her cümle burada yazar. Yazarken: kısa ve somut
/// cümleler, deyim yok, en fazla dört resim, korkutan veya yarım kalan olay
/// yok. Soru soran her sahne konuşmadan, dokunarak da cevaplanabilmelidir.
/// TODO(içerik): İngilizce sahneler (dil seçeneğiyle birlikte).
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

const _breathe = CalmChoice(
  '🫧',
  'Nefes alalım',
  goTo: 'nefes',
  words: ['nefes', 'sakinle', 'rahatla'],
);
const _story = CalmChoice(
  '📖',
  'Masal anlat',
  goTo: 'masallar',
  words: ['masal', 'hikaye', 'hikâye', 'anlat'],
);
const _play = CalmChoice(
  '🎈',
  'Birlikte oynayalım',
  goTo: 'oyna',
  words: ['oyna', 'oyun'],
);
const _quiet = CalmChoice('🤫', 'Sessiz kalalım', goTo: calmQuiet);
const _family = CalmChoice(
  '📻',
  'Ailemle konuş',
  action: CompanionAction.talkToParent,
  words: ['aile', 'anne', 'baba', 'telsiz'],
);
const _help = CalmChoice(
  '🆘',
  'Yardım iste',
  action: CompanionAction.askForHelp,
  words: ['yardım'],
);

const calmScenes = <String, CalmScene>{
  calmMenu: CalmScene(
    'Şimdi ne yapalım?',
    choices: [_breathe, _story, _play, _quiet],
  ),
  calmQuiet: CalmScene(
    'Tamam. Ben sessizce yanındayım.',
    resting: true,
    choices: [CalmChoice('💬', 'Konuşalım', goTo: calmMenu)],
  ),

  // --- Güvenlik, ihtiyaç ve duygular ---
  'yardim': CalmScene(
    'Bunu söylediğin için teşekkür ederim. Ailene hemen haber verelim.',
    choices: [_help, _family],
  ),
  'aile': CalmScene(
    'Aileni istiyorsun. Onlara şimdi haber verebiliriz.',
    choices: [_family, _help],
  ),
  'ihtiyac': CalmScene(
    'Bunu söylemen çok iyi oldu. Ailene haber verelim.',
    choices: [_family, _help],
  ),
  'gurultu': CalmScene(
    'Etraf sana çok gelmiş olabilir. Kulaklarını kapatabilirsin. '
    'Ben de sessiz olayım mı?',
    choices: [
      CalmChoice('🤫', 'Evet, sessiz ol', goTo: calmQuiet, words: ['evet']),
      _breathe,
      _family,
    ],
    next: calmQuiet,
  ),
  'uzgun': CalmScene(
    'Üzgün hissettiğini duydum. Üzülmek normaldir. Ben yanındayım.',
    choices: [_breathe, _story, _family, _quiet],
    next: 'nefes',
  ),
  'korkmus': CalmScene(
    'Korktuğunu duydum. Ben yanındayım. Birlikte yavaşça nefes alabiliriz.',
    choices: [_breathe, _story, _family, _quiet],
    next: 'nefes',
  ),
  'kizgin': CalmScene(
    'Kızgın hissediyorsun. Kızmak da bir duygudur. '
    'Ellerini sık ve yavaşça bırak.',
    choices: [_breathe, _story, _family, _quiet],
    next: 'nefes',
  ),
  'yorgun': CalmScene(
    'Yorulmuşsun. Dinlenmek iyi gelir. Gözlerini kapatabilirsin.',
    choices: [_story, _quiet],
    next: calmQuiet,
  ),

  // --- Nefes ---
  'nefes': CalmScene(
    'Bana bak. Ben büyürken nefes al, küçülürken ver.',
    breathe: true,
    next: 'nefes_sonu',
  ),
  'nefes_sonu': CalmScene(
    'Şimdi nasıl hissediyorsun?',
    choices: [
      CalmChoice(
        '😌',
        'Daha iyi',
        goTo: calmMenu,
        says: 'Bunu duyduğuma sevindim.',
        words: ['iyi', 'güzel', 'mutlu', 'rahat', 'sakin'],
      ),
      CalmChoice(
        '😟',
        'Hâlâ kötü',
        goTo: 'destek',
        says: 'Sorun değil. Bunu söylediğin iyi oldu.',
        words: ['kötü'],
        isNo: true,
      ),
      CalmChoice(
        '🫧',
        'Bir daha',
        goTo: 'nefes',
        words: ['bir daha', 'tekrar', 'yine', 'nefes'],
      ),
    ],
    next: calmMenu,
  ),
  'destek': CalmScene(
    'Ben yanındayım. Ne istersin?',
    choices: [_family, _help, _story, _quiet],
  ),

  // --- Masallar ---
  'masallar': CalmScene(
    'Hangi masalı anlatayım?',
    choices: [
      CalmChoice('☁️', 'Küçük bulut', goTo: 'masal_bulut', words: ['bulut']),
      CalmChoice(
        '🐢',
        'Kaplumbağa',
        goTo: 'masal_kaplumbaga',
        words: ['kaplumba'],
      ),
      CalmChoice('⭐', 'Yıldız', goTo: 'masal_yildiz', words: ['yıldız']),
    ],
    next: 'masal_bulut',
  ),

  'masal_bulut': CalmScene(
    'Küçük bir bulut gökyüzünde yavaşça geziyordu. '
    'Aşağıda bir orman ve bir deniz gördü. Nereye gitsin?',
    picture: '☁️',
    choices: [
      CalmChoice('🌳', 'Ormana', goTo: 'bulut_orman', words: ['orman']),
      CalmChoice('🌊', 'Denize', goTo: 'bulut_deniz', words: ['deniz']),
    ],
    next: 'bulut_orman',
  ),
  'bulut_orman': CalmScene(
    'Bulut ormana geldi. Yapraklar yavaşça sallanıyordu. '
    'Dalda küçük bir kuş vardı. Kuş ne yapsın?',
    picture: '🌳',
    choices: [
      CalmChoice(
        '🎵',
        'Şarkı söylesin',
        goTo: 'bulut_son',
        says: 'Kuş yumuşak bir şarkı söyledi. Bulut onu dinledi.',
        words: ['şarkı', 'söyle', 'ötsün'],
      ),
      CalmChoice(
        '😴',
        'Uyusun',
        goTo: 'bulut_son',
        says: 'Kuş gözlerini kapattı ve uyudu. Bulut hiç ses çıkarmadı.',
        words: ['uyu'],
      ),
    ],
    heard: 'Bu güzel bir fikir.',
    next: 'bulut_son',
  ),
  'bulut_deniz': CalmScene(
    'Bulut denize geldi. Dalgalar yavaşça gelip gidiyordu. '
    'Suda bir balık vardı. Balık ne yapsın?',
    picture: '🌊',
    choices: [
      CalmChoice(
        '🫧',
        'Baloncuk yapsın',
        goTo: 'bulut_son',
        says: 'Balık küçük baloncuklar yaptı. Baloncuklar yavaşça yükseldi.',
        words: ['balon', 'köpük'],
      ),
      CalmChoice(
        '🐟',
        'Yüzsün',
        goTo: 'bulut_son',
        says: 'Balık yavaşça yüzdü. Bulut da onunla birlikte ilerledi.',
        words: ['yüz'],
      ),
    ],
    heard: 'Bu güzel bir fikir.',
    next: 'bulut_son',
  ),
  'bulut_son': CalmScene(
    'Akşam oldu. Yıldızlar göründü. '
    'Küçük bulut gözlerini kapattı ve dinlendi. Masal bitti.',
    picture: '🌙',
    next: calmMenu,
  ),

  'masal_kaplumbaga': CalmScene(
    'Küçük bir kaplumbağa yavaşça yürüyordu. Hiç acele etmiyordu. '
    'Yolda bir çiçek gördü. Çiçek ne renk olsun?',
    picture: '🐢',
    choices: [
      CalmChoice(
        '💛',
        'Sarı',
        goTo: 'kaplumbaga_yagmur',
        says: 'Çiçek sarıydı ve çok güzel kokuyordu.',
      ),
      CalmChoice(
        '💜',
        'Mor',
        goTo: 'kaplumbaga_yagmur',
        says: 'Çiçek mordu ve çok güzel kokuyordu.',
      ),
      CalmChoice(
        '🤍',
        'Beyaz',
        goTo: 'kaplumbaga_yagmur',
        says: 'Çiçek beyazdı ve çok güzel kokuyordu.',
      ),
    ],
    heard: 'Bu güzel bir renk.',
    next: 'kaplumbaga_yagmur',
  ),
  'kaplumbaga_yagmur': CalmScene(
    'Sonra yağmur yağmaya başladı. Kaplumbağa nereye girsin?',
    picture: '🌧️',
    choices: [
      CalmChoice(
        '🐢',
        'Kabuğuna',
        goTo: 'kaplumbaga_son',
        says: 'Kabuğunun içi sıcak ve sessizdi. Kaplumbağa orada dinlendi.',
        words: ['kabu'],
      ),
      CalmChoice(
        '🍃',
        'Yaprağın altına',
        goTo: 'kaplumbaga_son',
        says: 'Yaprak büyüktü. Kaplumbağa hiç ıslanmadı.',
        words: ['yapra'],
      ),
    ],
    heard: 'Bu güzel bir fikir.',
    next: 'kaplumbaga_son',
  ),
  'kaplumbaga_son': CalmScene(
    'Yağmur durdu. Güneş çıktı. '
    'Kaplumbağa yavaşça evine yürüdü. Masal bitti.',
    picture: '🌤️',
    next: calmMenu,
  ),

  'masal_yildiz': CalmScene(
    'Gökyüzünde küçük bir yıldız vardı. Uykusu gelmişti. '
    'Önce iyi geceler demek istedi. Kime söylesin?',
    picture: '⭐',
    choices: [
      CalmChoice(
        '🌙',
        'Aya',
        goTo: 'yildiz_sira',
        says: 'Ay da yıldıza iyi geceler dedi.',
        words: ['ay'],
      ),
      CalmChoice(
        '🦉',
        'Baykuşa',
        goTo: 'yildiz_sira',
        says: 'Baykuş da yıldıza iyi geceler dedi.',
        words: ['baykuş', 'kuş'],
      ),
    ],
    heard: 'O da yıldıza iyi geceler dedi.',
    next: 'yildiz_sira',
  ),
  'yildiz_sira': CalmScene(
    'Şimdi sıra sende. Yıldıza iyi geceler der misin?',
    picture: '⭐',
    choices: [
      CalmChoice(
        '💬',
        'İyi geceler',
        goTo: 'yildiz_son',
        says: 'Yıldız seni duydu.',
        words: ['iyi geceler'],
      ),
      CalmChoice(
        '👋',
        'El salladım',
        goTo: 'yildiz_son',
        says: 'Yıldız seni gördü.',
        words: ['el salla', 'salla'],
      ),
    ],
    next: 'yildiz_son',
  ),
  'yildiz_son': CalmScene(
    'Yıldızın ışığı yavaşça azaldı. Yıldız uyudu. '
    'Gökyüzü sessizdi. Masal bitti.',
    picture: '🌌',
    next: calmMenu,
  ),

  // --- Küçük oyunlar ---
  'oyna': CalmScene(
    'Ne oynayalım?',
    choices: [
      CalmChoice('🔎', 'Renk bulalım', goTo: 'renk_mavi', words: ['renk']),
      CalmChoice('🐾', 'Hayvanlar', goTo: 'hayvanlar', words: ['hayvan']),
      CalmChoice('🔢', 'Sayalım', goTo: 'say', words: ['say']),
    ],
    next: 'renk_mavi',
  ),

  'renk_mavi': CalmScene(
    'Etrafına yavaşça bak. Mavi bir şey görüyor musun? '
    'Bulunca adını söyle.',
    picture: '🔵',
    choices: [
      CalmChoice(
        '👀',
        'Buldum',
        goTo: 'renk_yesil',
        says: _found,
        words: _foundWords,
      ),
      CalmChoice(
        '🤷',
        'Göremiyorum',
        goTo: 'renk_yesil',
        says: 'Sorun değil.',
        isNo: true,
      ),
    ],
    heard: _found,
    next: 'renk_yesil',
  ),
  'renk_yesil': CalmScene(
    'Şimdi yeşil bir şey arayalım. Görünce bana söyle.',
    picture: '🟢',
    choices: [
      CalmChoice(
        '👀',
        'Buldum',
        goTo: 'renk_sari',
        says: _found,
        words: _foundWords,
      ),
      CalmChoice(
        '🤷',
        'Göremiyorum',
        goTo: 'renk_sari',
        says: 'Sorun değil.',
        isNo: true,
      ),
    ],
    heard: _found,
    next: 'renk_sari',
  ),
  'renk_sari': CalmScene(
    'Son renk sarı. Sarı bir şey var mı?',
    picture: '🟡',
    choices: [
      CalmChoice(
        '👀',
        'Buldum',
        goTo: 'renk_son',
        says: _found,
        words: _foundWords,
      ),
      CalmChoice(
        '🤷',
        'Göremiyorum',
        goTo: 'renk_son',
        says: 'Sorun değil.',
        isNo: true,
      ),
    ],
    heard: _found,
    next: 'renk_son',
  ),
  'renk_son': CalmScene(
    'Üç renk aradık. Etrafına çok dikkatli baktın.',
    picture: '🌈',
    next: calmMenu,
  ),

  'hayvanlar': CalmScene(
    'Hangi hayvanı düşünelim?',
    picture: '🐾',
    choices: [
      CalmChoice('🐱', 'Kedi', goTo: 'kedi'),
      CalmChoice('🐶', 'Köpek', goTo: 'kopek', words: ['köpe']),
      CalmChoice('🐦', 'Kuş', goTo: 'kus'),
      CalmChoice('🐟', 'Balık', goTo: 'balik', words: ['balı']),
    ],
    heard: 'O da güzel bir hayvan.',
    next: calmMenu,
  ),
  'kedi': CalmScene(
    'Kedinin tüyleri yumuşaktır. Kedi rahatlayınca mırlar. '
    'Sen de yavaşça mırlar mısın?',
    picture: '🐱',
    choices: [
      CalmChoice(
        '😺',
        'Mırladım',
        goTo: 'hayvanlar',
        says: 'Ne yumuşak bir ses.',
        words: ['mır'],
      ),
      _otherAnimal,
    ],
    heard: 'Seni duydum.',
    next: calmMenu,
  ),
  'kopek': CalmScene(
    'Köpek sevinince kuyruğunu sallar. Sen de elini yavaşça sallar mısın?',
    picture: '🐶',
    choices: [
      CalmChoice(
        '👋',
        'Salladım',
        goTo: 'hayvanlar',
        says: 'Çok güzel salladın.',
        words: ['salla'],
      ),
      _otherAnimal,
    ],
    next: calmMenu,
  ),
  'kus': CalmScene(
    'Kuş kanatlarını açar ve uçar. Sen de kollarını yavaşça açar mısın?',
    picture: '🐦',
    choices: [
      CalmChoice(
        '🙆',
        'Açtım',
        goTo: 'hayvanlar',
        says: 'Kolların kocaman açıldı.',
        words: ['açtım', 'açıyorum'],
      ),
      _otherAnimal,
    ],
    next: calmMenu,
  ),
  'balik': CalmScene(
    'Balık suda sessizce yüzer. Ağzından baloncuk çıkar. '
    'Sen de yavaşça üfler misin?',
    picture: '🐟',
    choices: [
      CalmChoice(
        '🫧',
        'Üfledim',
        goTo: 'hayvanlar',
        says: 'Çok yavaş ve güzel üfledin.',
        words: ['üfle'],
      ),
      _otherAnimal,
    ],
    next: calmMenu,
  ),

  'say': CalmScene(
    'Parmaklarını göster. Birlikte yavaşça sayalım.',
    picture: '🖐️',
    next: 'say_1',
  ),
  'say_1': CalmScene('Bir.', picture: '1️⃣', next: 'say_2'),
  'say_2': CalmScene('İki.', picture: '2️⃣', next: 'say_3'),
  'say_3': CalmScene('Üç.', picture: '3️⃣', next: 'say_4'),
  'say_4': CalmScene('Dört.', picture: '4️⃣', next: 'say_5'),
  'say_5': CalmScene('Beş.', picture: '5️⃣', next: 'say_son'),
  'say_son': CalmScene(
    'Beşe kadar saydık. Bir daha sayalım mı?',
    picture: '🖐️',
    choices: [
      CalmChoice(
        '🔁',
        'Bir daha',
        goTo: 'say',
        words: ['bir daha', 'tekrar', 'yine', 'evet'],
      ),
      CalmChoice(
        '🎈',
        'Başka oyun',
        goTo: 'oyna',
        words: ['başka', 'oyun'],
        isNo: true,
      ),
    ],
    next: calmMenu,
  ),
};

const _found = 'Ne güzel buldun.';
const _foundWords = ['bul', 'gördüm', 'var', 'burada'];

const _otherAnimal = CalmChoice(
  '🐾',
  'Başka hayvan',
  goTo: 'hayvanlar',
  words: ['başka'],
  isNo: true,
);
