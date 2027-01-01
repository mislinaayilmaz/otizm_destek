import 'dart:math';

import 'package:otizm_destek/backend/models/companion_action.dart';
import 'package:otizm_destek/backend/models/emotion.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

import 'child_words.dart';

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
  const QuickReply(this.emoji, this.text, [this.wants]);

  final String emoji;
  final String text;

  /// Cevabın istediği bölüm; kapalıysa kart gösterilmez.
  final CompanionAction? wants;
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
    required this.strings,
    this.closed = const {},
    Random? random,
  }) : _random = random ?? Random();

  final String childName;

  /// Bulut'un konuştuğu dildeki sözler; çocuktan da bu dilde söz beklenir.
  final AppStrings strings;
  late final _words = ChildWords.of(strings.localeName);

  /// Ebeveynin kapattığı bölümler; Bulut bunları önermez.
  final Set<CompanionAction> closed;
  final Random _random;
  List<CompanionAction> _lastActions = const [];
  CompanionAction? _lastSuggestion;
  final _lastVariant = <String, int>{};

  static List<QuickReply> quickReplies(AppStrings strings) => [
    QuickReply('😊', strings.sayImHappy),
    QuickReply('😢', strings.sayImSad),
    QuickReply('😨', strings.sayImScared),
    QuickReply('😠', strings.sayImAngry),
    QuickReply('😴', strings.sayImTired),
    QuickReply('🔊', strings.sayTooLoud),
    QuickReply('🧸', strings.sayWantToPlay, CompanionAction.games),
    QuickReply('🤗', strings.sayWantHug),
  ];

  /// Kapalı bir bölümü isteten kart gösterilmez.
  List<QuickReply> get openQuickReplies => [
    for (final quick in quickReplies(strings))
      if (!closed.contains(quick.wants)) quick,
  ];

  bool _isOpen(CompanionAction action) => !closed.contains(action);

  static List<BreathStep> breathing(AppStrings strings) => [
    BreathStep(
      strings.breathStart,
      BreathPhase.rest,
      const Duration(seconds: 3),
    ),
    BreathStep(
      strings.breathIn1,
      BreathPhase.inhale,
      const Duration(seconds: 4),
    ),
    BreathStep(
      strings.breathOut1,
      BreathPhase.exhale,
      const Duration(seconds: 5),
    ),
    BreathStep(
      strings.breathIn2,
      BreathPhase.inhale,
      const Duration(seconds: 4),
    ),
    BreathStep(
      strings.breathOut2,
      BreathPhase.exhale,
      const Duration(seconds: 5),
    ),
    BreathStep(
      strings.breathIn3,
      BreathPhase.inhale,
      const Duration(seconds: 4),
    ),
    BreathStep(
      strings.breathOut3,
      BreathPhase.exhale,
      const Duration(seconds: 5),
    ),
    BreathStep(strings.breathEnd, BreathPhase.rest, const Duration(seconds: 3)),
  ];

  /// Sohbetin ilk cümlesi; "Modunu seç"te seçilen duyguya göre değişir.
  CompanionReply greet(Emotion? mood) {
    final name = childName;
    final restIdea = _isOpen(CompanionAction.videos)
        ? strings.talkOfferCalmVideo
        : _breathTogether;
    final reply = switch (mood) {
      null => CompanionReply(strings.talkHello(name)),
      Emotion.happy => CompanionReply(
        strings.talkHelloHappy(name),
        actions: const [CompanionAction.games, CompanionAction.videos],
        mood: mood,
      ),
      Emotion.calm => CompanionReply(strings.talkHelloCalm(name), mood: mood),
      Emotion.sad => CompanionReply(
        strings.talkHelloSad(name),
        actions: const [CompanionAction.breathe, CompanionAction.talkToParent],
        mood: mood,
        autoStart: CompanionAction.breathe,
      ),
      Emotion.angry => CompanionReply(
        strings.talkHelloAngry(name),
        actions: const [CompanionAction.breathe],
        mood: mood,
        autoStart: CompanionAction.breathe,
      ),
      Emotion.scared => CompanionReply(
        strings.talkHelloScared(name, _familyOrBreath),
        actions: const [CompanionAction.talkToParent, CompanionAction.breathe],
        mood: mood,
        autoStart: CompanionAction.talkToParent,
      ),
      Emotion.tired => CompanionReply(
        strings.talkHelloTired(name, restIdea),
        actions: const [CompanionAction.videos, CompanionAction.breathe],
        mood: mood,
        autoStart: CompanionAction.videos,
      ),
    };
    return _remember(reply);
  }

  CompanionReply respond(String utterance) =>
      _remember(_reply(_words.normalize(utterance)));

  String get _breathTogether => strings.talkOfferBreath;

  String get _familyOrBreath => _isOpen(CompanionAction.talkToParent)
      ? strings.talkOfferFamily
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
        strings.talkTellByWalkie(text),
        actions: const [CompanionAction.talkToParent],
        autoStart: CompanionAction.talkToParent,
      );
    }
    return CompanionReply(
      strings.talkTellByHelp(text),
      actions: const [CompanionAction.askForHelp],
      autoStart: CompanionAction.askForHelp,
    );
  }

  CompanionReply get _closedReply =>
      CompanionReply(strings.talkClosed, actions: [CompanionAction.breathe]);

  CompanionReply _bored() {
    final games = _isOpen(CompanionAction.games);
    final videos = _isOpen(CompanionAction.videos);
    if (!games && !videos) {
      return CompanionReply(
        strings.talkBoredNothing,
        actions: [CompanionAction.breathe],
      );
    }
    return CompanionReply(
      [
        strings.talkBored,
        if (games) strings.talkBoredGame,
        if (videos) strings.talkBoredVideo,
      ].join(' '),
      actions: const [CompanionAction.games, CompanionAction.videos],
    );
  }

  CompanionReply _negatedReply(String negated) {
    if (_words.says(negated, _words.refusing)) return _refused;
    final feelsBad = _words.says(negated, _words.goodFeelings);
    return CompanionReply(
      strings.talkNegated,
      actions: feelsBad
          ? const [CompanionAction.breathe, CompanionAction.talkToParent]
          : const [],
    );
  }

  CompanionReply get _refused => CompanionReply(strings.talkRefused);

  CompanionReply _reply(String sentence) {
    // Güvenlik sözleri cümlenin tamamında aranır: şüphedeyken yardım önerilir.
    final (rest, negated) = _words.splitNegated(sentence);
    final name = childName;

    if (sentence.isEmpty) {
      return CompanionReply(
        _vary('empty', [strings.talkEmpty1, strings.talkEmpty2]),
      );
    }

    // Güvenlik her şeyden önce.
    if (_words.needsHelp(sentence)) {
      return CompanionReply(
        strings.talkNeedsHelp,
        actions: [CompanionAction.askForHelp, CompanionAction.talkToParent],
        autoStart: CompanionAction.askForHelp,
      );
    }

    bool has(List<String> stems) => _words.says(rest, stems);
    final feeling = _words.feeling(rest);
    if (_words.isOverwhelmed(rest)) {
      return CompanionReply(
        strings.talkTooMuch,
        actions: [CompanionAction.breathe],
        autoStart: CompanionAction.breathe,
      );
    }

    // Duygular.
    if (feeling == Emotion.sad) {
      return CompanionReply(
        _vary('sad', [strings.talkSad1, strings.talkSad2]),
        actions: const [CompanionAction.breathe, CompanionAction.talkToParent],
        mood: Emotion.sad,
        autoStart: CompanionAction.breathe,
      );
    }
    if (feeling == Emotion.scared) {
      return CompanionReply(
        strings.talkScared(_familyOrBreath),
        actions: const [CompanionAction.talkToParent, CompanionAction.breathe],
        mood: Emotion.scared,
        autoStart: CompanionAction.talkToParent,
      );
    }
    if (feeling == Emotion.angry) {
      return CompanionReply(
        strings.talkAngry,
        actions: [CompanionAction.breathe],
        mood: Emotion.angry,
        autoStart: CompanionAction.breathe,
      );
    }
    if (feeling == Emotion.tired) {
      final restIdea = _isOpen(CompanionAction.videos)
          ? strings.talkRestVideo
          : strings.talkRestEyes;
      return CompanionReply(
        strings.talkTired(restIdea),
        actions: const [CompanionAction.videos, CompanionAction.breathe],
        mood: Emotion.tired,
        autoStart: CompanionAction.videos,
      );
    }

    // İhtiyaçlar: aileye ulaşmayı kolaylaştır.
    if (_words.isHungry(rest)) {
      return _tellFamily(strings.talkHungry);
    }
    if (_words.isThirsty(rest)) {
      return _tellFamily(strings.talkThirsty);
    }
    if (_words.needsToilet(rest)) {
      return _tellFamily(strings.talkToilet);
    }
    if (has(_words.hug)) {
      return CompanionReply(
        strings.talkHug,
        actions: [CompanionAction.talkToParent],
      );
    }
    if (_words.wantsFamily(rest)) {
      return _tellFamily(strings.talkMissFamily);
    }

    // İstekler.
    if (has(_words.bored)) {
      return _bored();
    }
    if (has(_words.play)) {
      if (!_isOpen(CompanionAction.games)) return _closedReply;
      return CompanionReply(
        strings.talkGames,
        actions: [CompanionAction.games],
        autoStart: CompanionAction.games,
      );
    }
    if (has(_words.watch)) {
      if (!_isOpen(CompanionAction.videos)) return _closedReply;
      return CompanionReply(
        strings.talkVideos,
        actions: [CompanionAction.videos],
        autoStart: CompanionAction.videos,
      );
    }
    if (has(_words.calmDown)) {
      return CompanionReply(
        strings.talkCalmDown,
        actions: [CompanionAction.breathe],
        autoStart: CompanionAction.breathe,
      );
    }
    if (feeling == Emotion.happy) {
      final askMore = _isOpen(CompanionAction.games)
          ? strings.talkAskPlay
          : strings.talkAskMore;
      return CompanionReply(
        _vary('happy', [strings.talkHappy1, strings.talkHappy2(askMore)]),
        actions: const [CompanionAction.games, CompanionAction.videos],
        mood: Emotion.happy,
      );
    }

    // Sohbet.
    if (has(_words.love)) {
      return CompanionReply(strings.talkLove);
    }
    if (has(_words.greeting)) {
      return CompanionReply(strings.talkGreeting(name));
    }
    if (has(_words.thanks)) {
      return CompanionReply(strings.talkWelcome);
    }
    if (has(_words.goodbye)) {
      return CompanionReply(strings.talkGoodbye(name));
    }
    if (_words.saysYes(rest)) {
      if (_lastActions.isNotEmpty) {
        return CompanionReply(
          strings.talkLetsStart,
          actions: _lastActions,
          startNow: _lastSuggestion ?? _lastActions.first,
        );
      }
      return CompanionReply(strings.talkWhatElse);
    }
    if (_words.saysNo(rest)) {
      return _refused;
    }
    if (negated.isNotEmpty) return _negatedReply(negated);

    return CompanionReply(
      _vary('unknown', [
        strings.talkUnknown1,
        strings.talkUnknown2,
        strings.talkUnknown3,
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
}
