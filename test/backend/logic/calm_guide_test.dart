import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/content/calm_scenes.dart';
import 'package:otizm_destek/backend/logic/calm_guide.dart';
import 'package:otizm_destek/backend/models/calm_scene.dart';
import 'package:otizm_destek/backend/models/companion_action.dart';
import 'package:otizm_destek/backend/models/emotion.dart';

import '../../support/texts.dart';

CalmGuide _guide({bool canTalkToFamily = true}) => CalmGuide(
  childName: 'Deniz',
  canTalkToFamily: canTalkToFamily,
  strings: turkish,
);

List<String> _labels(CalmTurn turn) => [for (final c in turn.choices) c.label];

/// Çocuk hiç cevap vermezse Bulut'un sırayla söyledikleri.
List<CalmTurn> _silence(CalmGuide guide, {int most = 40}) {
  final turns = <CalmTurn>[];
  while (turns.length < most) {
    turns.add(guide.goOn());
    if (turns.last.resting) break;
  }
  return turns;
}

void main() {
  group('açılış', () {
    test('adıyla selamlar ve en fazla dört seçenek sunar', () {
      final turn = _guide().start();
      expect(turn.text, contains('Deniz'));
      expect(turn.choices, hasLength(4));
      expect(turn.asks, isTrue);
    });

    test('yardım çağrısından geldiyse aile gelene kadar yanında kalır', () {
      expect(
        _guide().start(waitingForFamily: true).text,
        contains('Ailen gelene kadar'),
      );
    });

    test('ailesi gelirken haber verir ve sohbet kaldığı yerden sürer', () {
      final guide = _guide()..start();
      final question = guide.answer('masal');
      final news = guide.familyIsComing();
      expect(news.text, contains('Ailen geliyor'));
      expect(_labels(news), _labels(question));
    });
  });

  group('çocuğun cevabına göre devam eder', () {
    test('söylenen seçenek o sahneyi açar', () {
      final guide = _guide()..start();
      expect(guide.answer('Bana masal anlatır mısın').choices, hasLength(3));
      expect(guide.answer('kaplumbağa').text, contains('kaplumbağa'));
    });

    test('masal çocuğun seçimine göre değişir', () {
      String story(String place) {
        final guide = _guide()..start();
        guide
          ..answer('masal')
          ..answer('bulut');
        return guide.answer(place).text;
      }

      expect(story('orman olsun'), contains('orman'));
      expect(story('denize gitsin'), contains('deniz'));
    });

    test('resme dokunmak ile söylemek aynı sonucu verir', () {
      final spoken = _guide()..start();
      final touched = _guide();
      final first = touched.start().choices.first;
      expect(touched.choose(first).text, spoken.answer(first.label).text);
    });

    test('beklenmeyen cevap yanlış sayılmaz, sohbet sürer', () {
      final guide = _guide()..start();
      guide.answer('oynayalım');
      guide.answer('renk');
      final next = guide.answer('kitap');
      expect(next.text, contains('Ne güzel buldun'));
      expect(next.text.toLowerCase(), isNot(contains('yanlış')));
    });

    test('"göremiyorum" kabul edilir ve başka renge geçilir', () {
      final guide = _guide()..start();
      guide.answer('oynayalım');
      final blue = guide.answer('renk');
      final next = guide.answer('göremiyorum');
      expect(next.text, contains('Sorun değil'));
      expect(next.text, isNot(contains(blue.text)));
    });

    test('istemediğini söyleyince vazgeçilir', () {
      final guide = _guide()..start();
      guide.answer('masal');
      final turn = guide.answer('masal istemiyorum');
      expect(turn.text, startsWith('Tamam'));
      expect(_labels(turn), contains('Nefes alalım'));
    });

    test('"evet" ilk seçeneği başlatır', () {
      final guide = _guide()..start();
      expect(guide.answer('evet').breathe, isTrue);
    });

    test('adı bilinmiyorsa selamda boşluk kalmaz', () {
      final turn = CalmGuide(
        childName: '',
        canTalkToFamily: true,
        strings: turkish,
      ).start();
      expect(turn.text, startsWith('Merhaba. Ben Bulut.'));
    });

    test('mutlu olduğunu söyleyince sevinir ve sürdürür', () {
      final guide = _guide()..start();
      final turn = guide.answer('çok mutluyum');
      expect(turn.text, startsWith('Bunu duyduğuma sevindim'));
      expect(turn.choices, hasLength(4));
      // Sessizlikten sayılmaz: masala kendiliğinden atlanmaz.
      expect(guide.goOn().text, contains('Acele yok'));
    });

    test('nefes bitince nasıl hissettiğini sorar', () {
      final guide = _guide()..start();
      expect(guide.answer('nefes alalım').breathe, isTrue);
      expect(guide.goOn().text, contains('nasıl hissediyorsun'));
    });
  });

  group('güvenlik ve duygular önce gelir', () {
    for (final said in ['kolum acıyor', 'yardım et', 'düştüm']) {
      test('masalın ortasında "$said" yardım önerir', () {
        final guide = _guide()..start();
        guide
          ..answer('masal')
          ..answer('bulut');
        final turn = guide.answer(said);
        expect(turn.choices.first.action, CompanionAction.askForHelp);
        // Çocuk susarsa Bulut masala dönmez; düğmeler ekranda kalır.
        final after = _silence(guide);
        expect(after.last.resting, isTrue);
        for (final t in after) {
          expect(t.choices.first.action, CompanionAction.askForHelp);
        }
      });
    }

    test('yardım önerisi "evet" ile sesle de onaylanır', () {
      final guide = _guide()..start();
      expect(guide.answer('kolum acıyor').action, isNull);
      expect(guide.answer('evet').action, CompanionAction.askForHelp);

      final again = _guide()..start();
      again.answer('yardım');
      expect(again.answer('yardım').action, CompanionAction.askForHelp);

      final family = _guide()..start();
      expect(family.answer('annem').action, isNull);
      expect(family.answer('annem').action, CompanionAction.talkToParent);
    });

    test('ailesini isteyen çocuk telsize, kapalıysa Yardım\'a yönlenir', () {
      final open = _guide()..start();
      expect(
        open.answer('annemi istiyorum').choices.first.action,
        CompanionAction.talkToParent,
      );
      final closed = _guide(canTalkToFamily: false)..start();
      final turn = closed.answer('annemi istiyorum');
      expect(turn.choices.first.action, CompanionAction.askForHelp);
      expect(turn.text.toLowerCase(), isNot(contains('telsiz')));
    });

    test('duygu adlandırılır, rapora yazılır ve destek önerilir', () {
      for (final (said, mood) in [
        ('çok korkuyorum', Emotion.scared),
        ('üzgünüm', Emotion.sad),
        ('kızgınım', Emotion.angry),
        ('yoruldum', Emotion.tired),
      ]) {
        final guide = _guide()..start();
        final turn = guide.answer(said);
        expect(turn.mood, mood, reason: said);
        expect(turn.choices, isNotEmpty, reason: said);
      }
      final guide = _guide()..start();
      expect(guide.answer('korkmuyorum').mood, isNull);
    });

    test('"sus" deyince hemen susar', () {
      for (final said in ['sus', 'dur', 'sessiz ol', 'yeter artık']) {
        final guide = _guide()..start();
        guide.answer('masal');
        expect(guide.answer(said).resting, isTrue, reason: said);
      }
      final guide = _guide()..start();
      expect(guide.answer('susadım').resting, isFalse);
      expect(guide.answer('konuşmak istiyorum').resting, isFalse);
    });
  });

  group('çocuk konuşmazsa', () {
    test('acele ettirmez, bir masal anlatır, sonra sessizce bekler', () {
      final guide = _guide()..start();
      final turns = _silence(guide);
      expect(turns.first.text, contains('Acele yok'));
      expect(turns.map((t) => t.text).join(' '), contains('Masal bitti'));
      expect(turns.last.resting, isTrue);
      expect(turns.length, lessThan(15));
    });

    test('anlaşılmayan gürültü sohbeti sonsuza kadar sürdürmez', () {
      final guide = _guide()..start();
      var heard = 0;
      while (!guide.answer('hmm').resting) {
        expect(++heard, lessThan(20));
      }
    });

    test('dinlenirken dokununca sohbet yeniden başlar', () {
      final guide = _guide()..start();
      guide.beQuiet();
      final turn = guide.wakeUp();
      expect(turn.resting, isFalse);
      expect(turn.choices, hasLength(4));
    });
  });

  for (final language in ['tr', 'en']) {
    group('içerik ($language)', () {
      final calmScenes = calmScenesIn(language);

      test(
        'her geçiş var olan bir sahneye gider, sahnelerin hepsine ulaşılır',
        () {
          final reached = {
            calmMenu,
            ...calmEntryScenes,
            for (final scene in calmScenes.values) ...[
              ?scene.next,
              for (final choice in scene.choices) ?choice.goTo,
            ],
          };
          expect(calmScenes.keys, containsAll(reached));
          expect(reached, containsAll(calmScenes.keys));
        },
      );

      test('kendiliğinden akan sahneler her zaman bir durakta biter', () {
        for (final start in calmScenes.keys) {
          String? id = start;
          var steps = 0;
          while (id != null) {
            id = calmScenes[id]!.next;
            expect(++steps, lessThan(12), reason: start);
          }
        }
      });

      test('kısa cümleler, en fazla dört resim, sesli okunabilir metin', () {
        calmScenes.forEach((id, scene) {
          expect(scene.choices.length, lessThanOrEqualTo(4), reason: id);
          final lines = [
            scene.text,
            ?scene.heard,
            for (final choice in scene.choices) ?choice.says,
          ];
          for (final line in lines) {
            for (final sentence in line.split(RegExp(r'(?<=[.?!])\s+'))) {
              expect(
                sentence.split(' ').length,
                lessThanOrEqualTo(12),
                reason: '$id: $sentence',
              );
            }
            expect(
              RegExp(r"^[\p{L}\s.,:?!']+$", unicode: true).hasMatch(line),
              isTrue,
              reason: '$id: yalnızca harf ve noktalama',
            );
          }
          for (final CalmChoice choice in scene.choices) {
            expect(
              (choice.goTo != null) ^ (choice.action != null),
              isTrue,
              reason: '$id: ${choice.label}',
            );
          }
        });
      });
    });
  }
}
