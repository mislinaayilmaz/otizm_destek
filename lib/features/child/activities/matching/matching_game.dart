import 'dart:math';

/// "Aynısını bul" turu: üstte bir resim, altta seçenekler.
class MatchingRound {
  const MatchingRound({required this.target, required this.options});

  final String target;

  /// [target] tam olarak bir kez bulunur.
  final List<String> options;
}

/// Eşleştirme oyununun kuralları; arayüzden bağımsızdır.
class MatchingGame {
  MatchingGame({required int difficulty, Random? random})
    : difficulty = difficulty.clamp(1, 3),
      _random = random ?? Random();

  // TODO(içerik): Çocuğun ilgi alanına göre resim setleri (trenler, hayvanlar…).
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

  /// 1 (kolay) – 3 (zor).
  final int difficulty;
  final Random _random;

  /// Kolay: 2, orta: 3, zor: 4 seçenek.
  int get optionCount => difficulty + 1;

  MatchingRound nextRound() {
    final shuffled = [...pictures]..shuffle(_random);
    final options = shuffled.take(optionCount).toList();
    final target = options[_random.nextInt(options.length)];
    return MatchingRound(target: target, options: options);
  }
}
