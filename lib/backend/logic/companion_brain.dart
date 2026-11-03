import 'dart:math';

import 'package:otizm_destek/backend/models/emotion.dart';

/// Bulut'un sohbet sonunda önerebileceği eylemler (ekranda büyük düğme olur).
enum CompanionAction {
  breathe('Birlikte nefes alalım', '🫧'),
  games('Oyun oynayalım', '🧩'),
  videos('Video izleyelim', '🎬'),
  talkToParent('Ailemle konuşayım', '📻'),
  askForHelp('Yardım iste', '🆘');

  const CompanionAction(this.label, this.emoji);

  final String label;
  final String emoji;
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
class CompanionBrain {
  CompanionBrain({required this.childName, Random? random})
    : _random = random ?? Random();

  final String childName;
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
        'İstersen ailenle konuşabilirsin.',
        actions: const [CompanionAction.talkToParent, CompanionAction.breathe],
        mood: mood,
        autoStart: CompanionAction.talkToParent,
      ),
      Emotion.tired => CompanionReply(
        'Merhaba $name. Yorgun hissediyorsun. Biraz dinlenelim mi? '
        'Sakin bir video izleyebiliriz.',
        actions: const [CompanionAction.videos, CompanionAction.breathe],
        mood: mood,
        autoStart: CompanionAction.videos,
      ),
    };
    return _remember(reply);
  }

  CompanionReply respond(String utterance) =>
      _remember(_reply(normalize(utterance)));

  CompanionReply _remember(CompanionReply reply) {
    _lastActions = reply.actions;
    _lastSuggestion = reply.autoStart;
    return reply;
  }

  CompanionReply _reply(String said) {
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
      return const CompanionReply(
        'Korktuğunu söyledin. Şu an güvendesin. Ben buradayım. '
        'İstersen ailenle konuşabilirsin.',
        actions: [CompanionAction.talkToParent, CompanionAction.breathe],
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
      return const CompanionReply(
        'Yorulmuşsun. Biraz dinlenmek çok iyi gelir. Sakin bir video '
        'izleyebilir ya da gözlerini biraz kapatabilirsin.',
        actions: [CompanionAction.videos, CompanionAction.breathe],
        mood: Emotion.tired,
        autoStart: CompanionAction.videos,
      );
    }

    // İhtiyaçlar: aileye ulaşmayı kolaylaştır.
    if (has(const ['acıktım', 'açım', 'yemek', 'karnım'])) {
      return const CompanionReply(
        'Karnın acıkmış olabilir. Bunu ailene söyleyelim mi? '
        'Telsizle onlara haber verebilirsin.',
        actions: [CompanionAction.talkToParent],
        autoStart: CompanionAction.talkToParent,
      );
    }
    if (has(const ['susadım', 'su iste', 'su içmek'])) {
      return const CompanionReply(
        'Susamışsın. Su içmek iyi gelir. İstersen ailene telsizle söyleyebilirsin.',
        actions: [CompanionAction.talkToParent],
        autoStart: CompanionAction.talkToParent,
      );
    }
    if (has(const ['tuvalet', 'çişim', 'kakam'])) {
      return const CompanionReply(
        'Tuvalete gitmen gerekiyorsa ailene haber verebilirsin. '
        'Telsiz düğmesine basman yeterli.',
        actions: [CompanionAction.talkToParent],
        autoStart: CompanionAction.talkToParent,
      );
    }
    if (has(const ['sarıl'])) {
      return const CompanionReply(
        'Sana kocaman, sıcacık bir sarılma gönderiyorum. '
        'Ailene sarılmak da çok iyi gelir.',
        actions: [CompanionAction.talkToParent],
      );
    }
    if (has(const ['anne', 'baba', 'ailem'])) {
      return const CompanionReply(
        'Aileni özlemiş olabilirsin. Telsizle onlarla konuşabilirsin. '
        'Düğmeye basılı tut ve konuş.',
        actions: [CompanionAction.talkToParent],
        autoStart: CompanionAction.talkToParent,
      );
    }

    // İstekler.
    if (has(const ['sıkıldım', 'sıkılıyorum', 'canım sıkıl'])) {
      return const CompanionReply(
        'Sıkıldın mı? Birlikte bir oyun oynayabiliriz. Ya da kısa bir video izleyebiliriz.',
        actions: [CompanionAction.games, CompanionAction.videos],
      );
    }
    if (has(const ['oyna', 'oyun'])) {
      return const CompanionReply(
        'Oyun oynamak çok güzel bir fikir! Oyunlar bölümüne gidebiliriz.',
        actions: [CompanionAction.games],
        autoStart: CompanionAction.games,
      );
    }
    if (has(const ['video', 'izle', 'çizgi film', 'film'])) {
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
          'Ne güzel! Gülümsediğini hayal ediyorum. Birlikte oyun oynamak ister misin?',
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
      return const CompanionReply(
        'Tamam, sorun değil. İstediğin zaman buradayım. Başka bir şey anlatmak ister misin?',
      );
    }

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
