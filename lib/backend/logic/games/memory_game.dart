import 'dart:math';

class MemoryCard {
  MemoryCard(this.emoji);

  final String emoji;
  bool faceUp = false;
  bool matched = false;
}

enum FlipResult {
  /// Kart zaten açık/eşleşmiş ya da iki kart açıkken dokunuldu.
  ignored,

  /// Turun ilk kartı açıldı.
  first,

  /// İkinci kart ilkinin eşi.
  match,

  /// İkinci kart eş değil; [MemoryBoard.hideUnmatched] ile kapatılır.
  mismatch,
}

/// Hafıza: kapalı kartlar arasından eşleri bul.
///
/// Kartlar az (3–6 çift) ve resimler büyük tutulur; yanlış eşleşmede
/// kartlar sakin bir beklemeden sonra kendiliğinden kapanır.
class MemoryBoard {
  MemoryBoard({required int difficulty, Random? random})
    : cards = _deal(difficulty.clamp(1, 3), random ?? Random());

  static const pictures = ['🐶', '🐱', '🐰', '🐻', '🦊', '🐸', '🐢', '🐝'];

  /// Kolay: 3 çift, orta: 4, zor: 6.
  static int pairsFor(int difficulty) => const [3, 4, 6][difficulty - 1];

  static List<MemoryCard> _deal(int difficulty, Random random) {
    final chosen = ([...pictures]..shuffle(random)).take(pairsFor(difficulty));
    return [
      for (final p in chosen) ...[MemoryCard(p), MemoryCard(p)],
    ]..shuffle(random);
  }

  final List<MemoryCard> cards;
  int? _firstIndex;
  int? _secondIndex;
  int moves = 0;

  bool get isComplete => cards.every((c) => c.matched);

  /// Eşleşmeyen iki kart açıkken yeni dokunuşlar beklenir.
  bool get waitingToHide => _secondIndex != null;

  FlipResult flip(int index) {
    final card = cards[index];
    if (card.faceUp || card.matched || waitingToHide) return FlipResult.ignored;

    card.faceUp = true;
    final firstIndex = _firstIndex;
    if (firstIndex == null) {
      _firstIndex = index;
      return FlipResult.first;
    }

    moves++;
    final first = cards[firstIndex];
    if (first.emoji == card.emoji) {
      first.matched = card.matched = true;
      _firstIndex = null;
      return FlipResult.match;
    }
    _secondIndex = index;
    return FlipResult.mismatch;
  }

  void hideUnmatched() {
    for (final i in [_firstIndex, _secondIndex].nonNulls) {
      cards[i].faceUp = false;
    }
    _firstIndex = _secondIndex = null;
  }
}
