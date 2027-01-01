import 'dart:math';

import 'package:otizm_destek/backend/models/emotion.dart';
import 'package:otizm_destek/backend/models/mistake.dart';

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
  ChoiceGame({required int difficulty, Random? random})
    : difficulty = difficulty.clamp(1, 3),
      random = random ?? Random();

  final int difficulty;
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
      instruction: 'Aynısını bul',
      promptEmoji: target,
      options: [for (final p in options) ChoiceOption(id: p, emoji: p)],
      correctId: target,
    );
  }
}

/// Renkler: gösterilen renkteki nesneyi seç.
class ColorGame extends ChoiceGame {
  ColorGame({required super.difficulty, super.random});

  /// Renk adı → (renk değeri, o renkteki nesneler).
  /// Tonlar yumuşak ama birbirinden net ayırt edilir.
  static const colors = <String, (int, List<String>)>{
    'Kırmızı': (0xFFE57373, ['🍎', '🍓', '🍒']),
    'Mavi': (0xFF64B5F6, ['🫐', '🐳', '🧢']),
    'Yeşil': (0xFF81C784, ['🍀', '🥦', '🐸']),
    'Sarı': (0xFFFFD54F, ['🍌', '🌻', '🐤']),
    'Turuncu': (0xFFFFB74D, ['🍊', '🥕', '🦊']),
    'Mor': (0xFFBA68C8, ['🍇', '🍆', '☂️']),
  };

  @override
  ChoiceRound nextRound() {
    final names = pick(colors.keys.toList(), optionCount);
    final target = names[random.nextInt(names.length)];
    final options = [
      for (final name in names)
        ChoiceOption(
          id: name,
          emoji: pick(colors[name]!.$2, 1).single,
          name: name,
        ),
    ];
    return ChoiceRound(
      instruction: '$target olanı bul',
      promptColor: colors[target]!.$1,
      promptLabel: target,
      options: options,
      correctId: target,
    );
  }
}

/// Duygular: söylenen duyguyu gösteren yüzü seç.
class EmotionGame extends ChoiceGame {
  EmotionGame({required super.difficulty, super.random});

  @override
  ChoiceRound nextRound() {
    final emotions = pick(Emotion.values, optionCount);
    final target = emotions[random.nextInt(emotions.length)];
    return ChoiceRound(
      instruction: '${target.label} olan yüzü bul',
      promptLabel: target.label,
      options: [
        for (final e in emotions)
          ChoiceOption(id: e.name, emoji: e.emoji, name: e.label),
      ],
      correctId: target.name,
    );
  }
}

/// Sayalım: kaç tane nesne olduğunu bul.
class CountingGame extends ChoiceGame {
  CountingGame({required super.difficulty, super.random});

  static const objects = <String, String>{
    '🍎': 'elma',
    '⭐': 'yıldız',
    '🐟': 'balık',
    '🎈': 'balon',
    '🌸': 'çiçek',
    '🚗': 'araba',
  };

  /// Kolay: en fazla 3, orta: 5, zor: 7.
  int get maxCount => 1 + difficulty * 2;

  @override
  ChoiceRound nextRound() {
    final emoji = pick(objects.keys.toList(), 1).single;
    final answer = 1 + random.nextInt(maxCount);
    final numbers = <int>{answer};
    while (numbers.length < optionCount) {
      numbers.add(1 + random.nextInt(maxCount + 1));
    }
    final sorted = numbers.toList()..sort();
    return ChoiceRound(
      instruction: 'Kaç tane ${objects[emoji]} var?',
      promptEmoji: List.filled(answer, emoji).join(' '),
      options: [for (final n in sorted) ChoiceOption(id: '$n', label: '$n')],
      correctId: '$answer',
    );
  }
}
