import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/logic/games/choice_games.dart';
import 'package:otizm_destek/backend/logic/games/memory_game.dart';
import 'package:otizm_destek/backend/logic/games/sequence_game.dart';

import '../../support/texts.dart';

void main() {
  group('seçmeli oyunlar', () {
    final games = <String, ChoiceGame Function(int)>{
      'eşleştirme': (d) =>
          MatchingGame(strings: turkish, difficulty: d, random: Random(1)),
      'renkler': (d) =>
          ColorGame(strings: turkish, difficulty: d, random: Random(2)),
      'duygular': (d) =>
          EmotionGame(strings: turkish, difficulty: d, random: Random(3)),
      'sayma': (d) =>
          CountingGame(strings: turkish, difficulty: d, random: Random(4)),
    };

    for (final entry in games.entries) {
      test('${entry.key}: doğru cevap seçeneklerde tam bir kez bulunur', () {
        for (final difficulty in [1, 2, 3]) {
          final game = entry.value(difficulty);
          for (var i = 0; i < 40; i++) {
            final round = game.nextRound();
            final ids = round.options.map((o) => o.id).toList();
            expect(
              ids.toSet().length,
              ids.length,
              reason: 'seçenekler tekrar etmemeli',
            );
            expect(ids.where((id) => id == round.correctId).length, 1);
            expect(round.options.length, optionCountFor(difficulty));
            expect(round.instruction, isNotEmpty);
          }
        }
      });
    }

    test('zorluk seçenek sayısını belirler ve 1–3 aralığına sıkıştırılır', () {
      expect(optionCountFor(1), 2);
      expect(optionCountFor(3), 4);
      expect(MatchingGame(strings: turkish, difficulty: 9).optionCount, 4);
    });

    test('eşleştirme iki turdan birinde çocuğun sevdiği resmi sorar', () {
      const favorites = ['🚇', '🚂'];
      final game = MatchingGame(
        strings: turkish,
        difficulty: 3,
        random: Random(8),
        favorites: favorites,
      );
      for (var i = 0; i < 40; i++) {
        final round = game.nextRound();
        expect(favorites.contains(round.correctId), i.isEven);
        expect(round.options.map((o) => o.id).toSet(), hasLength(4));
        expect(round.options.map((o) => o.id), contains(round.correctId));
      }
    });

    test('sayma oyununda gösterilen nesne sayısı doğru cevaptır', () {
      final game = CountingGame(
        strings: turkish,
        difficulty: 2,
        random: Random(7),
      );
      for (var i = 0; i < 30; i++) {
        final round = game.nextRound();
        final count = round.promptEmoji!.split(' ').length;
        expect('$count', round.correctId);
        expect(count, lessThanOrEqualTo(game.maxCount));
      }
    });
  });

  group('sıralama oyunu', () {
    test('adımlar yalnızca doğru sırayla yerleşir', () {
      final round = SequenceGame(
        strings: turkish,
        difficulty: 2,
        random: Random(5),
      ).nextRound();
      expect(round.ordered.length, 4);

      final wrong = round.ordered.last;
      expect(round.tap(wrong), SequenceTapResult.wrong);
      expect(round.placed, 0);

      for (var i = 0; i < round.ordered.length - 1; i++) {
        expect(round.tap(round.ordered[i]), SequenceTapResult.correct);
      }
      expect(round.tap(round.ordered.last), SequenceTapResult.completed);
      expect(round.isComplete, isTrue);
    });

    test('karışık sıra hiçbir zaman zaten doğru sıra olmaz', () {
      final game = SequenceGame(
        strings: turkish,
        difficulty: 1,
        random: Random(11),
      );
      for (var i = 0; i < 50; i++) {
        final round = game.nextRound();
        final same = List.generate(
          round.ordered.length,
          (j) => identical(round.ordered[j], round.shuffled[j]),
        ).every((x) => x);
        expect(same, isFalse);
      }
    });
  });

  group('hafıza oyunu', () {
    test('zorluğa göre çift sayısı ve her resimden iki kart', () {
      final board = MemoryBoard(difficulty: 1, random: Random(3));
      expect(board.cards.length, 6);
      final counts = <String, int>{};
      for (final c in board.cards) {
        counts[c.emoji] = (counts[c.emoji] ?? 0) + 1;
      }
      expect(counts.values.every((n) => n == 2), isTrue);
    });

    test('eşleşen kartlar açık kalır, eşleşmeyenler kapanır, oyun biter', () {
      final board = MemoryBoard(difficulty: 1, random: Random(3));
      int indexOf(String emoji, {int skip = -1}) {
        for (var i = 0; i < board.cards.length; i++) {
          if (i != skip && board.cards[i].emoji == emoji) return i;
        }
        throw StateError('bulunamadı');
      }

      // Önce yanlış bir eşleşme.
      final a = 0;
      final b = board.cards.indexWhere((c) => c.emoji != board.cards[a].emoji);
      expect(board.flip(a), FlipResult.first);
      expect(board.flip(b), FlipResult.mismatch);
      expect(
        board.flip(indexOf(board.cards[a].emoji, skip: a)),
        FlipResult.ignored,
      );
      board.hideUnmatched();
      expect(board.cards[a].faceUp, isFalse);

      // Sonra hepsini doğru eşleştir.
      for (var i = 0; i < board.cards.length; i++) {
        if (board.cards[i].matched) continue;
        expect(board.flip(i), FlipResult.first);
        expect(
          board.flip(indexOf(board.cards[i].emoji, skip: i)),
          FlipResult.match,
        );
      }
      expect(board.isComplete, isTrue);
    });
  });
}
