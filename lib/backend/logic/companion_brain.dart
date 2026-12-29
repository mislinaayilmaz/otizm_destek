import 'dart:math';

import 'package:otizm_destek/backend/models/activity_type.dart';
import 'package:otizm_destek/backend/models/emotion.dart';

/// Bulut'un sohbet sonunda önerebileceği eylemler (ekranda büyük düğme olur).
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

class CompanionReply {
  const CompanionReply(
    this.text, {
    this.actions = const [],
    this.mood,
    this.autoStart,
    this.startNow,
  });

  /// Sesli okunan ve altyazı olarak gösterilen metin.
  final String text;
  final List<CompanionAction> actions;

  /// Çocuğun sözlerinden anlaşılan duygu; ebeveyn raporundaki duygu
  /// günlüğüne eklenir. (Konuşmanın kendisi kaydedilmez.)
  final Emotion? mood;

  /// Önerilen varsayılan eylem: çocuk "evet" derse bu başlatılır.
  final CompanionAction? autoStart;

  /// Ekranın hemen başlatması gereken eylem. Yalnızca çocuk bir öneriye
  /// "evet" dediğinde dolar; yanlış duyulan bir sözcük ekranı kendi kendine
  /// değiştirmesin diye öneriler asla doğrudan başlatılmaz.
  final CompanionAction? startNow;
}

/// Konuşamayan veya konuşmak istemeyen çocuklar için hazır, resimli cevaplar.
class QuickReply {
  const QuickReply(this.emoji, this.text);

  final String emoji;
  final String text;
}

/// Nefes egzersizinin bir adımı; ekrandaki Bulut buna göre büyür/küçülür.
enum BreathPhase { rest, inhale, exhale }

class BreathStep {
  const BreathStep(this.text, this.phase, this.duration);

  final String text;
  final BreathPhase phase;
  final Duration duration;
}

/// Bulut: çocuğu dinleyen ve sakinleştiren sohbet arkadaşı.
///
/// Kural tabanlıdır: anahtar sözcüklerle çocuğun ne hissettiğini veya neye
/// ihtiyacı olduğunu anlar ve kısa, sıcak, yargılamayan cevaplar verir.
/// Cevap ilkeleri:
/// - Duyguyu adlandır ve kabul et ("Üzgün olmak normaldir").
/// - Kısa cümleler, basit sözcükler, deyim yok.
/// - Bir veya iki seçenek sun, zorlama.
/// - Güvenlik her şeyden önce gelir: acı/yardım sözleri hemen yardım önerir.
/// - Ebeveynin kapattığı bölüm ne önerilir ne de sözü edilir.
/// - Emin olunmayan duygu ("mutlu değilim") rapora yazılmaz, sorulur.
class CompanionBrain {
  CompanionBrain({
    required this.childName,
    this.closed = const {},
    Random? random,
  }) : _random = random ?? Random();

  final String childName;

  /// Ebeveynin kapattığı bölümler; Bulut bunları önermez.
  final Set<CompanionAction> closed;
  final Random _random;
  List<CompanionAction> _lastActions = const [];
  CompanionAction? _lastSuggestion;
  final _lastVariant = <String, int>{};

  static const quickReplies = [
    QuickReply('😊', 'Mutluyum'),
    QuickReply('😢', 'Üzgünüm'),
    QuickReply('😨', 'Korkuyorum'),
    QuickReply('😠', 'Kızgınım'),
    QuickReply('😴', 'Yoruldum'),
    QuickReply('🔊', 'Ses çok fazla'),
    QuickReply('🧸', 'Oynamak istiyorum'),
    QuickReply('🤗', 'Sarılmak istiyorum'),
  ];

  /// Kapalı bir bölümü isteten kart gösterilmez.
  List<QuickReply> get openQuickReplies => [
    for (final quick in quickReplies)
      if (_isOpen(CompanionAction.games) || quick.text != 'Oynamak istiyorum')
        quick,
  ];

  bool _isOpen(CompanionAction action) => !closed.contains(action);

  static const breathing = [
    BreathStep(
      'Birlikte nefes alalım. Rahatça otur.',
      BreathPhase.rest,
      Duration(seconds: 3),
    ),
    BreathStep(
      'Burnundan yavaşça nefes al.',
      BreathPhase.inhale,
      Duration(seconds: 4),
    ),
    BreathStep(
      'Şimdi ağzından yavaşça ver.',
      BreathPhase.exhale,
      Duration(seconds: 5),
    ),
    BreathStep(
      'Yine burnundan yavaşça al.',
      BreathPhase.inhale,
      Duration(seconds: 4),
    ),
    BreathStep('Ve yavaşça ver.', BreathPhase.exhale, Duration(seconds: 5)),
    BreathStep(
      'Bir kez daha, yavaşça al.',
      BreathPhase.inhale,
      Duration(seconds: 4),
    ),
    BreathStep('Ve bırak.', BreathPhase.exhale, Duration(seconds: 5)),
    BreathStep(
      'Çok güzel yaptın. Şimdi biraz daha sakinsin.',
      BreathPhase.rest,
      Duration(seconds: 3),
    ),
  ];

  /// Sohbetin ilk cümlesi; "Modunu seç"te seçilen duyguya göre değişir.
  CompanionReply greet(Emotion? mood) {
    final name = childName;
    final reply = switch (mood) {
      null => CompanionReply(
        'Merhaba $name! Ben Bulut. Bugün nasıl hissediyorsun? '
        'Bana söyleyebilir ya da aşağıdaki resimlerden birini seçebilirsin.',
      ),
      Emotion.happy => CompanionReply(
        'Merhaba $name! Mutlu olduğunu duymak beni çok sevindirdi. '
        'Bugün seni ne mutlu etti?',
        actions: const [CompanionAction.games, CompanionAction.videos],
        mood: mood,
      ),
      Emotion.calm => CompanionReply(
        'Merhaba $name. Sakin hissetmen ne güzel. '
        'Birlikte biraz sohbet edelim mi?',
        mood: mood,
      ),
      Emotion.sad => CompanionReply(
        'Merhaba $name. Üzgün hissettiğini söyledin. Bu çok normal. '
        'Ben yanındayım. İstersen birlikte yavaşça nefes alalım.',
        actions: const [CompanionAction.breathe, CompanionAction.talkToParent],
        mood: mood,
        autoStart: CompanionAction.breathe,
      ),
      Emotion.angry => CompanionReply(
        'Merhaba $name. Kızgın hissediyorsun. Kızmak da bir duygudur, '
        'sorun değil. Hadi birlikte yavaşça nefes alalım.',
        actions: const [CompanionAction.breathe],
        mood: mood,
        autoStart: CompanionAction.breathe,
      ),
      Emotion.scared => CompanionReply(
        'Merhaba $name. Korktuğunu söyledin. Şu an güvendesin, ben buradayım. '
        '$_familyOrBreath',
        actions: const [CompanionAction.talkToParent, CompanionAction.breathe],
        mood: mood,
        autoStart: CompanionAction.talkToParent,
      ),
      Emotion.tired => CompanionReply(
        'Merhaba $name. Yorgun hissediyorsun. Biraz dinlenelim mi? '
        '${_isOpen(CompanionAction.videos) ? 'Sakin bir video izleyebiliriz.' : _breathTogether}',
        actions: const [CompanionAction.videos, CompanionAction.breathe],
        mood: mood,
        autoStart: CompanionAction.videos,
      ),
    };
    return _remember(reply);
  }

  CompanionReply respond(String utterance) =>
      _remember(_reply(normalize(utterance)));

  static const _breathTogether = 'İstersen birlikte yavaşça nefes alalım.';

  String get _familyOrBreath => _isOpen(CompanionAction.talkToParent)
      ? 'İstersen ailenle konuşabilirsin.'
      : _breathTogether;

  /// Kapalı bölümleri cevaptan ayıklar; öneri kapalıysa kalan ilk eylem önerilir.
  CompanionReply _remember(CompanionReply reply) {
    final actions = reply.actions.where(_isOpen).toList();
    var suggestion = reply.autoStart;
    if (suggestion != null && !_isOpen(suggestion)) {
      suggestion = actions.firstOrNull;
    }
    _lastActions = actions;
    _lastSuggestion = suggestion;
    return CompanionReply(
      reply.text,
      actions: actions,
      mood: reply.mood,
      autoStart: suggestion,
      startNow: reply.startNow,
    );
  }

  /// Çocuğun bir ihtiyacı: aileye telsizle, telsiz kapalıysa Yardım'la ulaşılır.
  CompanionReply _tellFamily(String text) {
    if (_isOpen(CompanionAction.talkToParent)) {
      return CompanionReply(
        '$text Telsizle ailene söyleyebilirsin.',
        actions: const [CompanionAction.talkToParent],
        autoStart: CompanionAction.talkToParent,
      );
    }
    return CompanionReply(
      '$text Yardım düğmesiyle ailene haber verebilirsin.',
      actions: const [CompanionAction.askForHelp],
      autoStart: CompanionAction.askForHelp,
    );
  }

  static const _closedReply = CompanionReply(
    'Bu bölüm şu an kapalı. İstersen biraz sohbet edelim '
    'ya da birlikte yavaşça nefes alalım.',
    actions: [CompanionAction.breathe],
  );

  CompanionReply _bored() {
    final games = _isOpen(CompanionAction.games);
    final videos = _isOpen(CompanionAction.videos);
    if (!games && !videos) {
      return const CompanionReply(
        'Sıkıldın mı? Bana bugün ne yaptığını anlatabilirsin. '
        'Ya da birlikte yavaşça nefes alalım.',
        actions: [CompanionAction.breathe],
      );
    }
    return CompanionReply(
      [
        'Sıkıldın mı?',
        if (games) 'Birlikte bir oyun oynayabiliriz.',
        if (videos) 'Kısa bir video izleyebiliriz.',
      ].join(' '),
      actions: const [CompanionAction.games, CompanionAction.videos],
    );
  }

  /// "mutlu değilim", "korkmuyorum" gibi olumsuz sözleri cümleden ayırır:
  /// geri kalan sözler ve olumsuz olanlar.
  ///
  /// Yardımcı sözcükten ("değilim", "istemiyorum", "hissetmiyorum") önceki
  /// sözcük de olumsuzdur; ama o kendi başına bir cümleyse ("üzgünüm
  /// istemiyorum") yerinde kalır.
  static (String, String) splitNegated(String said) {
    final rest = <String>[];
    final negated = <String>[];
    for (final word in said.split(' ')) {
      final helper = _negativeHelper.hasMatch(word);
      if (!helper && !_negativeVerb.hasMatch(word)) {
        rest.add(word);
        continue;
      }
      if (helper && rest.isNotEmpty && !_fullSentence.hasMatch(rest.last)) {
        negated.add(rest.removeLast());
      }
      negated.add(word);
    }
    return (rest.join(' '), negated.join(' '));
  }

  static final _negativeHelper = RegExp('^(değil|istemi|isteme|hissetm)');
  static final _negativeVerb = RegExp('.(m[ıiuü]yor|m[ae]d[ıi])');
  static final _fullSentence = RegExp(r'[ıiuü]m$');

  CompanionReply _negatedReply(String negated) {
    if (negated.contains('istem')) return _refused;
    final feelsBad = const [
      'mutlu',
      'iyi',
      'güzel',
      'sakin',
    ].any(negated.contains);
    return CompanionReply(
      'Bunu bana söylediğin için teşekkür ederim. Şu an nasıl hissediyorsun? '
      'Aşağıdaki resimlerden birini seçebilirsin.',
      actions: feelsBad
          ? const [CompanionAction.breathe, CompanionAction.talkToParent]
          : const [],
    );
  }

  static const _refused = CompanionReply(
    'Tamam, sorun değil. İstediğin zaman buradayım. Başka bir şey anlatmak ister misin?',
  );

  CompanionReply _reply(String sentence) {
    // Güvenlik sözleri cümlenin tamamında aranır: şüphedeyken yardım önerilir.
    final (rest, negated) = splitNegated(sentence);
    var said = sentence;
    bool has(List<String> words) => words.any(said.contains);
    final name = childName;

    if (said.isEmpty) {
      return CompanionReply(
        _vary('empty', [
          'Seni dinliyorum. Hazır olduğunda konuşabilirsin.',
          'Acele etme. İstersen aşağıdaki resimlerden birini seçebilirsin.',
        ]),
      );
    }

    // Güvenlik her şeyden önce.
    if (has(const [
      'acıyor',
      'ağrı',
      'yardım',
      'imdat',
      'düştüm',
      'kanıyor',
      'yaralan',
      'canım yanıyor',
      'kayboldum',
    ])) {
      return const CompanionReply(
        'Bunu bana söylediğin için teşekkür ederim. Ailene hemen haber '
        'verebiliriz. Yardım düğmesine basabilirsin.',
        actions: [CompanionAction.askForHelp, CompanionAction.talkToParent],
        autoStart: CompanionAction.askForHelp,
      );
    }

    said = rest;
    if (has(const [
      'gürültü',
      'ses çok',
      'çok ses',
      'kulağım',
      'çok parlak',
      'ışık çok',
      'kalabalık',
      'bunaldım',
    ])) {
      return const CompanionReply(
        'Etraf sana çok fazla gelmiş olabilir. Bu çok normal. Sessiz bir yere '
        'geçebilir ya da kulaklarını kapatabilirsin. İstersen birlikte nefes alalım.',
        actions: [CompanionAction.breathe],
        autoStart: CompanionAction.breathe,
      );
    }

    // Duygular.
    if (has(const [
      'üzgün',
      'üzüldüm',
      'ağlıyorum',
      'ağladım',
      'mutsuz',
      'kötüyüm',
      'kötü hissed',
    ])) {
      return CompanionReply(
        _vary('sad', [
          'Üzgün hissettiğini anlıyorum. Üzgün olmak normaldir. Ben buradayım, seni dinliyorum.',
          'Üzüldüğünü söylediğin için teşekkür ederim. İstersen neden üzüldüğünü anlatabilirsin. İstersen de birlikte nefes alalım.',
        ]),
        actions: const [CompanionAction.breathe, CompanionAction.talkToParent],
        mood: Emotion.sad,
        autoStart: CompanionAction.breathe,
      );
    }
    if (has(const ['kork', 'endişe', 'kabus', 'ürktüm'])) {
      return CompanionReply(
        'Korktuğunu söyledin. Şu an güvendesin. Ben buradayım. '
        '$_familyOrBreath',
        actions: const [CompanionAction.talkToParent, CompanionAction.breathe],
        mood: Emotion.scared,
        autoStart: CompanionAction.talkToParent,
      );
    }
    if (has(const ['kızgın', 'kızdım', 'sinir', 'öfke', 'bağırmak'])) {
      return const CompanionReply(
        'Kızgın hissediyorsun. Kızmak da bir duygudur, sorun değil. Hadi '
        'birlikte yavaşça nefes alalım. Ellerini sıkıp bırakmak da iyi gelebilir.',
        actions: [CompanionAction.breathe],
        mood: Emotion.angry,
        autoStart: CompanionAction.breathe,
      );
    }
    if (has(const ['yorgun', 'yoruldum', 'uykum', 'uyumak', 'uykulu'])) {
      return CompanionReply(
        'Yorulmuşsun. Biraz dinlenmek çok iyi gelir. '
        '${_isOpen(CompanionAction.videos) ? 'Sakin bir video izleyebilir ya da gözlerini biraz kapatabilirsin.' : 'Gözlerini biraz kapatabilirsin.'}',
        actions: const [CompanionAction.videos, CompanionAction.breathe],
        mood: Emotion.tired,
        autoStart: CompanionAction.videos,
      );
    }

    // İhtiyaçlar: aileye ulaşmayı kolaylaştır.
    if (has(const ['acıktım', 'açım', 'yemek', 'karnım'])) {
      return _tellFamily('Karnın acıkmış olabilir.');
    }
    if (has(const ['susadım', 'su iste', 'su içmek'])) {
      return _tellFamily('Susamışsın. Su içmek iyi gelir.');
    }
    if (has(const ['tuvalet', 'çişim', 'kakam'])) {
      return _tellFamily('Tuvalete gitmen gerekiyor.');
    }
    if (has(const ['sarıl'])) {
      return const CompanionReply(
        'Sana kocaman, sıcacık bir sarılma gönderiyorum. '
        'Ailene sarılmak da çok iyi gelir.',
        actions: [CompanionAction.talkToParent],
      );
    }
    if (has(const ['anne', 'baba', 'ailem'])) {
      return _tellFamily('Aileni özlemiş olabilirsin.');
    }

    // İstekler.
    if (has(const ['sıkıldım', 'sıkılıyorum', 'canım sıkıl'])) {
      return _bored();
    }
    if (has(const ['oyna', 'oyun'])) {
      if (!_isOpen(CompanionAction.games)) return _closedReply;
      return const CompanionReply(
        'Oyun oynamak çok güzel bir fikir! Oyunlar bölümüne gidebiliriz.',
        actions: [CompanionAction.games],
        autoStart: CompanionAction.games,
      );
    }
    if (has(const ['video', 'izle', 'çizgi film', 'film'])) {
      if (!_isOpen(CompanionAction.videos)) return _closedReply;
      return const CompanionReply(
        'Birlikte bir video izleyebiliriz. Videolar bölümünde güzel videolar var.',
        actions: [CompanionAction.videos],
        autoStart: CompanionAction.videos,
      );
    }
    if (has(const ['sakin', 'nefes', 'rahatla'])) {
      return const CompanionReply(
        'Birlikte sakinleşelim. Yavaşça nefes alıp vereceğiz.',
        actions: [CompanionAction.breathe],
        autoStart: CompanionAction.breathe,
      );
    }
    if (has(const [
      'mutlu',
      'iyiyim',
      'güzel',
      'harika',
      'sevindim',
      'neşeli',
      'eğlen',
    ])) {
      return CompanionReply(
        _vary('happy', [
          'Bunu duyduğuma çok sevindim! Mutlu olduğunda ben de mutlu oluyorum. Bugün en çok neyi sevdin?',
          'Ne güzel! Gülümsediğini hayal ediyorum. '
              '${_isOpen(CompanionAction.games) ? 'Birlikte oyun oynamak ister misin?' : 'Biraz daha anlatır mısın?'}',
        ]),
        actions: const [CompanionAction.games, CompanionAction.videos],
        mood: Emotion.happy,
      );
    }

    // Sohbet.
    if (has(const ['seni seviyorum', 'seni sevdim'])) {
      return const CompanionReply('Ben de seninle konuşmayı çok seviyorum.');
    }
    if (has(const ['merhaba', 'selam', 'günaydın', 'iyi akşamlar'])) {
      return CompanionReply(
        'Merhaba $name! Seni görmek çok güzel. Bugün nasılsın?',
      );
    }
    if (has(const ['teşekkür', 'sağ ol', 'sağol'])) {
      return const CompanionReply('Rica ederim. Seninle konuşmak çok güzel.');
    }
    if (has(const ['hoşça kal', 'görüşürüz', 'bay bay', 'güle güle'])) {
      return CompanionReply('Hoşça kal $name. Ne zaman istersen buradayım.');
    }
    if (has(const ['evet', 'olur', 'tamam'])) {
      if (_lastActions.isNotEmpty) {
        return CompanionReply(
          'Harika. Hadi başlayalım.',
          actions: _lastActions,
          startNow: _lastSuggestion ?? _lastActions.first,
        );
      }
      return const CompanionReply('Tamam. Başka ne anlatmak istersin?');
    }
    if (has(const ['hayır', 'istemiyorum', 'yok'])) {
      return _refused;
    }
    if (negated.isNotEmpty) return _negatedReply(negated);

    return CompanionReply(
      _vary('unknown', [
        'Seni dinliyorum. Biraz daha anlatır mısın?',
        'Anladım. Bunu bana söylediğin için teşekkür ederim. İstersen aşağıdaki resimlerden birini seçebilirsin.',
        'Seninle konuşmak çok güzel. Şu an nasıl hissediyorsun?',
      ]),
    );
  }

  /// Aynı konuda art arda aynı cümleyi kurmamak için.
  String _vary(String key, List<String> options) {
    var index = _random.nextInt(options.length);
    if (options.length > 1 && index == _lastVariant[key]) {
      index = (index + 1) % options.length;
    }
    _lastVariant[key] = index;
    return options[index];
  }

  /// Türkçe büyük/küçük harf dönüşümü ve noktalama temizliği.
  static String normalize(String text) => text
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
