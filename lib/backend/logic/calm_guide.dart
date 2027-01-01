import 'package:otizm_destek/backend/content/calm_scenes.dart';
import 'package:otizm_destek/backend/models/calm_scene.dart';
import 'package:otizm_destek/backend/models/companion_action.dart';
import 'package:otizm_destek/backend/models/emotion.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

import 'child_words.dart';

/// Bulut'un sıradaki sözü ve ekranın ona göre yapacağı iş.
class CalmTurn {
  const CalmTurn(
    this.text, {
    this.picture,
    this.choices = const [],
    this.breathe = false,
    this.resting = false,
    this.mood,
    this.action,
  });

  final String text;
  final String? picture;
  final List<CalmChoice> choices;

  /// Söz bitince nefes egzersizi yapılır, ardından [CalmGuide.goOn].
  final bool breathe;

  /// Bulut susar ve dinlemez; çocuk dokununca [CalmGuide.wakeUp].
  final bool resting;

  /// Çocuğun söylediği duygu; ebeveyn raporuna eklenir. (Sohbetin kendisi
  /// kaydedilmez.)
  final Emotion? mood;

  /// Çocuk öneriye "evet" dedi: ekran Yardım'ı veya Telsiz'i açar.
  final CompanionAction? action;

  /// Çocuktan cevap beklenir mi? Beklenmezse Bulut kendiliğinden sürdürür.
  bool get asks => choices.isNotEmpty && !resting;
}

/// Sakinleş'te Bulut'un sohbetini yürütür: hazır sahneler arasında çocuğun
/// cevabına göre ilerler, çocuk susarsa kendisi oyalar.
///
/// Acı ve yardım sözleri her şeyden önce gelir. Yanlış duyulan bir sözcük
/// ekranı değiştirmesin diye Yardım ve Telsiz önce sorulur; çocuk resme
/// dokununca veya "evet" deyince açılır.
class CalmGuide {
  CalmGuide({
    required this.childName,
    required this.canTalkToFamily,
    required this.strings,
  });

  final String childName;

  /// Ebeveyn Telsiz'i kapattıysa önerilmez, yalnızca Yardım gösterilir.
  final bool canTalkToFamily;

  /// Bulut'un konuştuğu dil; sahneler ve çocuğun sözleri de bu dildedir.
  final AppStrings strings;
  late final _words = ChildWords.of(strings.localeName);
  late final _scenes = calmScenesIn(strings.localeName);

  String _id = calmMenu;

  /// Cevapsız geçen duraklar. Çocuk katıldığında sıfırlanır.
  int _quiet = 0;
  int _storiesTold = 0;

  /// Yardım veya Telsiz'i öneren sahneler.
  static const _offers = {'yardim', 'aile', 'ihtiyac'};

  CalmScene get _scene => _scenes[_id]!;

  CalmTurn start({bool waitingForFamily = false}) {
    _id = calmMenu;
    return _turn(
      [
        childName.isEmpty
            ? strings.guideHello
            : strings.guideHelloName(childName),
        strings.guideIAmHere,
        if (waitingForFamily) strings.guideUntilFamily,
        strings.guideWhatNow,
      ].join(' '),
    );
  }

  /// Çocuk bir resme dokundu. [CalmChoice.action] olanları ekran açar.
  CalmTurn choose(CalmChoice choice) {
    _quiet = 0;
    return _go(choice.goTo ?? _id, before: choice.says);
  }

  /// Çocuk konuştu.
  CalmTurn answer(String said) {
    final sentence = _words.normalize(said);
    if (sentence.isEmpty) return goOn();
    if (_words.needsHelp(sentence)) {
      return _offer(CompanionAction.askForHelp);
    }

    final (rest, negated) = _words.splitNegated(sentence);
    if (_words.saysExactly(rest, _words.quiet)) return beQuiet();

    final choice = _matching(_choices, rest);
    if (choice != null) return _pick(choice);

    if (_words.wantsFamily(rest)) {
      return _offer(CompanionAction.talkToParent);
    }
    if (_words.isHungry(rest) ||
        _words.isThirsty(rest) ||
        _words.needsToilet(rest)) {
      return _understood('ihtiyac');
    }
    if (_words.isOverwhelmed(rest)) return _understood('gurultu');
    final mood = _words.feeling(rest);
    final comfort = switch (mood) {
      Emotion.sad => 'uzgun',
      Emotion.scared => 'korkmus',
      Emotion.angry => 'kizgin',
      Emotion.tired => 'yorgun',
      _ => null,
    };
    if (comfort != null) return _understood(comfort, mood: mood);
    if (mood == Emotion.happy) {
      _quiet = 0;
      return _go(_scene.next ?? _id, before: strings.guideGlad);
    }

    // Masalın ortasında "nefes alalım" da denebilir.
    final wish = _matching(_scenes[calmMenu]!.choices, rest);
    if (wish != null) return _pick(wish);

    if (negated.isNotEmpty || _words.saysNo(rest)) return _refused();
    if (_words.saysYes(rest) && _choices.isNotEmpty) {
      return _pick(_choices.first);
    }

    // Anlaşılmayan söz yanlış sayılmaz; sohbet sürer.
    final next = _scene.next;
    if (next == null) return goOn();
    return _go(next, before: _scene.heard ?? strings.guideHeard);
  }

  /// Çocuk cevap vermedi veya cevap beklenmiyordu.
  CalmTurn goOn() {
    final next = _scene.next;
    if (next != null) return _go(next);
    _quiet++;
    if (_quiet == 1) return _turn(strings.guideNoHurry);
    // Yardım gibi bir öneri beklerken masala geçilmez; resimleri ekranda kalır.
    if (_id != calmMenu) {
      return _turn(strings.guideQuietly, resting: true);
    }
    if (_quiet == 2) {
      final story = calmStories[_storiesTold++ % calmStories.length];
      return _go(story, before: strings.guideStory);
    }
    return beQuiet();
  }

  /// Bulut susar; çocuk isteyince yeniden konuşur.
  CalmTurn beQuiet() => _go(calmQuiet);

  CalmTurn wakeUp() {
    _quiet = 0;
    return _go(calmMenu);
  }

  /// Ebeveyn "geliyorum" dedi: haber verilir, sohbet kaldığı yerden sürer.
  CalmTurn familyIsComing() =>
      _turn(strings.familyComingSpoken, resting: _scene.resting);

  CalmTurn _understood(String id, {Emotion? mood}) {
    _quiet = 0;
    return _go(id, mood: mood);
  }

  CalmTurn _pick(CalmChoice choice) {
    final action = choice.action;
    return action == null ? choose(choice) : _offer(action);
  }

  /// İlk söyleyişte sorulur, soruluyorken onaylanınca açılır.
  CalmTurn _offer(CompanionAction action) {
    if (_offers.contains(_id) && _choices.any((c) => c.action == action)) {
      return CalmTurn('', action: action);
    }
    return _understood(
      action == CompanionAction.askForHelp ? 'yardim' : 'aile',
    );
  }

  CalmTurn _refused() {
    for (final choice in _choices) {
      if (choice.isNo) return choose(choice);
    }
    if (_id == calmMenu) return beQuiet();
    _quiet = 0;
    return _go(calmMenu, before: strings.guideOkay);
  }

  CalmChoice? _matching(List<CalmChoice> choices, String sentence) {
    for (final choice in choices) {
      final label = _words.normalize(choice.label);
      if (_words.says(sentence, [label, ...choice.words])) return choice;
    }
    return null;
  }

  List<CalmChoice> get _choices => [
    for (final choice in _scene.choices)
      if (canTalkToFamily || choice.action != CompanionAction.talkToParent)
        choice,
  ];

  CalmTurn _go(String id, {String? before, Emotion? mood}) {
    _id = id;
    return _turn(
      [?before, _scene.text].join(' '),
      breathe: _scene.breathe,
      resting: _scene.resting,
      mood: mood,
    );
  }

  CalmTurn _turn(
    String text, {
    bool breathe = false,
    bool resting = false,
    Emotion? mood,
  }) => CalmTurn(
    text,
    picture: _scene.picture,
    choices: _choices,
    breathe: breathe,
    resting: resting,
    mood: mood,
  );
}
