import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/logic/companion_brain.dart';
import 'package:otizm_destek/backend/models/emotion.dart';

void main() {
  CompanionBrain brain() =>
      CompanionBrain(childName: 'Deniz', random: Random(1));

  test('Türkçe büyük harf ve noktalama normalize edilir', () {
    expect(CompanionBrain.normalize('İYİYİM!  Işık çok.'), 'iyiyim ışık çok');
  });

  test('her duygu için selamlama o duyguya uygun ve adını içerir', () {
    for (final mood in [null, ...Emotion.values]) {
      final reply = brain().greet(mood);
      expect(reply.text, contains('Deniz'));
      expect(reply.mood, mood);
    }
    expect(brain().greet(Emotion.sad).autoStart, CompanionAction.breathe);
    expect(
      brain().greet(Emotion.scared).actions,
      contains(CompanionAction.talkToParent),
    );
  });

  test('acı ve yardım sözleri her şeyden önce yardım önerir', () {
    for (final said in ['Kolum acıyor', 'yardım et', 'Düştüm ve çok üzgünüm']) {
      final reply = brain().respond(said);
      expect(reply.actions.first, CompanionAction.askForHelp, reason: said);
    }
  });

  test('hazır cevap kartlarının hepsi anlaşılır', () {
    final b = brain();
    for (final quick in CompanionBrain.quickReplies) {
      final reply = b.respond(quick.text);
      expect(
        reply.text,
        isNot(contains('Biraz daha anlatır mısın')),
        reason: quick.text,
      );
    }
  });

  test('duygular algılanır ve duygu günlüğüne eklenecek şekilde döner', () {
    expect(brain().respond('Çok üzgünüm').mood, Emotion.sad);
    expect(brain().respond('Korkuyorum').mood, Emotion.scared);
    expect(brain().respond('Kızgınım').mood, Emotion.angry);
    expect(brain().respond('Bugün çok mutluyum').mood, Emotion.happy);
    expect(brain().respond('Uykum geldi').mood, Emotion.tired);
  });

  test('"evet" bir önceki öneriyi başlatır', () {
    final b = brain();
    b.greet(Emotion.angry);
    final reply = b.respond('evet');
    expect(reply.startNow, CompanionAction.breathe);
  });

  test('öneriler kendiliğinden başlamaz, yalnızca "evet" ile başlar', () {
    final b = brain();
    expect(b.respond('kolum acıyor').startNow, isNull);
    expect(b.respond('evet').startNow, CompanionAction.askForHelp);
  });

  test('anlaşılmayan sözlere nazik bir cevap verilir', () {
    final reply = brain().respond('mavi zürafa');
    expect(reply.text, isNotEmpty);
    expect(reply.actions, isEmpty);
  });

  test('nefes egzersizi nefes alıp verme adımlarını içerir', () {
    final phases = CompanionBrain.breathing.map((s) => s.phase).toSet();
    expect(phases, containsAll(BreathPhase.values));
  });
}
