import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/features/child/activities/matching/matching_game.dart';

void main() {
  test('zorluk seviyesi seçenek sayısını belirler', () {
    expect(MatchingGame(difficulty: 1).optionCount, 2);
    expect(MatchingGame(difficulty: 2).optionCount, 3);
    expect(MatchingGame(difficulty: 3).optionCount, 4);
    expect(MatchingGame(difficulty: 9).optionCount, 4);
  });

  test('hedef resim seçeneklerde tam olarak bir kez bulunur', () {
    final game = MatchingGame(difficulty: 3, random: Random(42));
    for (var i = 0; i < 50; i++) {
      final round = game.nextRound();
      expect(round.options.toSet().length, round.options.length);
      expect(round.options.where((o) => o == round.target).length, 1);
    }
  });
}
