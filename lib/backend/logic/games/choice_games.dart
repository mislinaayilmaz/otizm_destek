import 'dart:math';

import 'package:otizm_destek/backend/models/emotion.dart';
import 'package:otizm_destek/backend/models/mistake.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

/// Seçmeli bir turdaki seçenek: resim, yazı veya renk.
class ChoiceOption {
  const ChoiceOption({required this.id, this.emoji, this.label, this.name});

  final String id;
  final String? emoji;
  final String? label;

  /// Ebeveyn raporundaki adı (ör. "Mavi"); yoksa ekranda görünen.
  final String? name;

  String get reportName => name ?? label ?? emoji ?? id;
}

/// "Doğru olanı seç" turu. Aynısını Bul, Renkler, Duygular ve Sayalım
/// oyunlarının hepsi bu yapıyı kullanır; ekran tek bir tasarımla çizilir.
class ChoiceRound {
  const ChoiceRound({
    required this.instruction,
    required this.options,
    required this.correctId,
    this.promptEmoji,
    this.promptColor,
    this.promptLabel,
  });

  /// Sesli okunan ve ekranda yazan yönerge ("Kırmızı olanı bul").
  final String instruction;

  /// Üstteki büyük gösterim: resim(ler), renk kutusu ve/veya yazı.
  final String? promptEmoji;
  final int? promptColor;
  final String? promptLabel;

  final List<ChoiceOption> options;
  final String correctId;

  bool isCorrect(String optionId) => optionId == correctId;

  /// Yanlış seçilen [option] için rapor satırı.
  Mistake mistake(ChoiceOption option) => Mistake(
    question: instruction,
    picked: option.reportName,
    expected: options.firstWhere((o) => o.id == correctId).reportName,
  );
}

/// Zorluk seviyesi (1–3) ile seçenek sayısı arasındaki ortak kural.
int optionCountFor(int difficulty) => difficulty.clamp(1, 3) + 1;

abstract class ChoiceGame {
  ChoiceGame({required int difficulty, required this.strings, Random? random})
    : difficulty = difficulty.clamp(1, 3),
      random = random ?? Random();

  final int difficulty;

  /// Yönergeler bu dilde okunur ve yazılır.
  final AppStrings strings;
  final Random random;

  int get optionCount => optionCountFor(difficulty);

  ChoiceRound nextRound();

  /// [pool] içinden [count] farklı öğe.
  List<T> pick<T>(List<T> pool, int count) =>
      ([...pool]..shuffle(random)).take(count).toList();
}

/// Aynısını Bul: üstteki resmin aynısını seç.
class MatchingGame extends ChoiceGame {
  MatchingGame({
    required super.difficulty,
    required super.strings,
    super.random,
    this.favorites = const [],
  });

  /// Çocuğun ilgi alanlarının resimleri; iki turdan birinde bunlardan sorulur.
  final List<String> favorites;
  bool _favoriteTurn = true;

  static const pictures = [
    '🐶',
    '🐱',
    '🐰',
    '🐻',
    '🐼',
    '🦊',
    '🐸',
    '🐵',
    '🍎',
    '🍌',
    '🍓',
    '🚗',
    '🚂',
    '⚽',
    '🌸',
    '⭐',
  ];

  @override
  ChoiceRound nextRound() {
    final others = [
      for (final picture in pictures)
        if (!favorites.contains(picture)) picture,
    ];
    final fromFavorites = _favoriteTurn && favorites.isNotEmpty;
    _favoriteTurn = !_favoriteTurn;
    final target = pick(fromFavorites ? favorites : others, 1).single;
    final options = [
      target,
      ...pick([...others]..remove(target), optionCount - 1),
    ]..shuffle(random);
    return ChoiceRound(
      instruction: strings.gameMatchAsk,
      promptEmoji: target,
      options: [for (final p in options) ChoiceOption(id: p, emoji: p)],
      correctId: target,
    );
  }
}

/// Renkler: gösterilen renkteki nesneyi seç.
class ColorGame extends ChoiceGame {
  ColorGame({required super.difficulty, required super.strings, super.random});

  /// Renk → (renk değeri, o renkteki nesneler).
  /// Tonlar yumuşak ama birbirinden net ayırt edilir.
  static const colors = <String, (int, List<String>)>{
    'red': (0xFFE57373, ['🍎', '🍓', '🍒']),
    'blue': (0xFF64B5F6, ['🫐', '🐳', '🧢']),
    'green': (0xFF81C784, ['🍀', '🥦', '🐸']),
    'yellow': (0xFFFFD54F, ['🍌', '🌻', '🐤']),
    'orange': (0xFFFFB74D, ['🍊', '🥕', '🦊']),
    'purple': (0xFFBA68C8, ['🍇', '🍆', '☂️']),
  };

  String _name(String color) => switch (color) {
    'red' => strings.colorRed,
    'blue' => strings.colorBlue,
    'green' => strings.colorGreen,
    'yellow' => strings.colorYellow,
    'orange' => strings.colorOrange,
    _ => strings.colorPurple,
  };

  @override
  ChoiceRound nextRound() {
    final shown = pick(colors.keys.toList(), optionCount);
    final target = shown[random.nextInt(shown.length)];
    return ChoiceRound(
      instruction: strings.gameColorsAsk(_midSentence(strings, _name(target))),
      promptColor: colors[target]!.$1,
      promptLabel: _name(target),
      options: [
        for (final color in shown)
          ChoiceOption(
            id: color,
            emoji: pick(colors[color]!.$2, 1).single,
            name: _name(color),
          ),
      ],
      correctId: target,
    );
  }
}

/// Türkçe yönergede ad başta durur ("Mavi olanı bul"), İngilizcede ortada
/// ("Find the blue one").
String _midSentence(AppStrings strings, String name) =>
    strings.localeName == 'tr' ? name : name.toLowerCase();

/// Duygular: söylenen duyguyu gösteren yüzü seç.
class EmotionGame extends ChoiceGame {
  EmotionGame({
    required super.difficulty,
    required super.strings,
    super.random,
  });

  @override
  ChoiceRound nextRound() {
    final emotions = pick(Emotion.values, optionCount);
    final target = emotions[random.nextInt(emotions.length)];
    return ChoiceRound(
      instruction: strings.gameEmotionsAsk(
        _midSentence(strings, target.label(strings)),
      ),
      promptLabel: target.label(strings),
      options: [
        for (final e in emotions)
          ChoiceOption(id: e.name, emoji: e.emoji, name: e.label(strings)),
      ],
      correctId: target.name,
    );
  }
}

/// Sayalım: kaç tane nesne olduğunu bul.
class CountingGame extends ChoiceGame {
  CountingGame({
    required super.difficulty,
    required super.strings,
    super.random,
  });

  static const objects = ['🍎', '⭐', '🐟', '🎈', '🌸', '🚗'];

  String _question(String emoji) => switch (emoji) {
    '🍎' => strings.countApples,
    '⭐' => strings.countStars,
    '🐟' => strings.countFish,
    '🎈' => strings.countBalloons,
    '🌸' => strings.countFlowers,
    _ => strings.countCars,
  };

  /// Kolay: en fazla 3, orta: 5, zor: 7.
  int get maxCount => 1 + difficulty * 2;

  @override
  ChoiceRound nextRound() {
    final emoji = pick(objects, 1).single;
    final answer = 1 + random.nextInt(maxCount);
    final numbers = <int>{answer};
    while (numbers.length < optionCount) {
      numbers.add(1 + random.nextInt(maxCount + 1));
    }
    final sorted = numbers.toList()..sort();
    return ChoiceRound(
      instruction: _question(emoji),
      promptEmoji: List.filled(answer, emoji).join(' '),
      options: [for (final n in sorted) ChoiceOption(id: '$n', label: '$n')],
      correctId: '$answer',
    );
  }
}
