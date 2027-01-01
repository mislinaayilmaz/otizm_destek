import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/content/calm_scenes.dart';
import 'package:otizm_destek/backend/logic/child_words.dart';
import 'package:otizm_destek/backend/logic/companion_brain.dart';
import 'package:otizm_destek/backend/models/companion_action.dart';
import 'package:otizm_destek/backend/models/emotion.dart';

import '../../support/texts.dart';

/// Bulut'un (İngilizcede Cloudy) İngilizce konuşan çocuğu anlaması.
void main() {
  CompanionBrain brain() =>
      CompanionBrain(childName: 'Alex', strings: english, random: Random(1));

  test('acı ve yardım sözleri her şeyden önce yardım önerir', () {
    for (final said in [
      'My arm hurts',
      'Help me!',
      'I fell and I am very sad',
      "I can't breathe",
    ]) {
      final reply = brain().respond(said);
      expect(reply.actions.first, CompanionAction.askForHelp, reason: said);
    }
  });

  test('duygular anlaşılır', () {
    const expected = {
      "I'm sad": Emotion.sad,
      'I am scared': Emotion.scared,
      'I am so angry': Emotion.angry,
      "I'm tired": Emotion.tired,
      'I feel happy': Emotion.happy,
    };
    for (final MapEntry(key: said, value: mood) in expected.entries) {
      expect(brain().respond(said).mood, mood, reason: said);
    }
  });

  test('olumsuz söylenen duygu o duygu sanılmaz', () {
    expect(brain().respond("I'm not happy").mood, isNot(Emotion.happy));
    expect(brain().respond("I don't feel good").mood, isNot(Emotion.happy));
    expect(brain().respond('I am not scared').mood, isNot(Emotion.scared));
    expect(
      brain().respond('I am not happy, I am very angry').mood,
      Emotion.angry,
    );
  });

  test('ihtiyaçlar aileye yönlendirir, benzer sözcükler yönlendirmez', () {
    for (final said in ['I am hungry', "I'm thirsty", 'I need the toilet']) {
      expect(
        brain().respond(said).actions,
        contains(CompanionAction.talkToParent),
        reason: said,
      );
    }
    for (final said in ['The weather is rainy', 'I like people']) {
      expect(
        brain().respond(said).actions,
        isNot(contains(CompanionAction.talkToParent)),
        reason: said,
      );
    }
  });

  test('"Good morning" mutluluk sayılmaz', () {
    final words = ChildWords.of('en');
    expect(words.feeling(words.normalize('Good morning!')), isNull);
  });

  test('hazır cevap kartlarının hepsi anlaşılır', () {
    final unknown = {
      for (var seed = 0; seed < 20; seed++)
        CompanionBrain(
          childName: 'Alex',
          strings: english,
          random: Random(seed),
        ).respond('blue giraffe').text,
    };
    for (final quick in CompanionBrain.quickReplies(english)) {
      expect(unknown, isNot(contains(brain().respond(quick.text).text)));
    }
  });

  test('sakinleşme sahneleri iki dilde aynı yapıdadır', () {
    final tr = calmScenesIn('tr');
    final en = calmScenesIn('en');
    expect(en.keys.toSet(), tr.keys.toSet());
    for (final id in tr.keys) {
      expect(en[id]!.next, tr[id]!.next, reason: id);
      expect(
        [for (final c in en[id]!.choices) (c.goTo, c.action, c.emoji)],
        [for (final c in tr[id]!.choices) (c.goTo, c.action, c.emoji)],
        reason: id,
      );
      expect(en[id]!.breathe, tr[id]!.breathe, reason: id);
    }
  });
}
