import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/frontend/router.dart';
import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/calm/bulut_orb.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

import '../support/fake_services.dart';
import 'test_app.dart';

const _childPrefs = {
  'paired_child_id': 'child_demo',
  'shared_phone': false,
  'location_setup': 'done',
};

/// Bulut sürekli hareket ettiği için `pumpAndSettle` kullanılamaz.
Future<void> _frames(WidgetTester tester, [int milliseconds = 900]) async {
  for (var passed = 0; passed < milliseconds; passed += 100) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<(ProviderContainer, TestDevice)> _openCalm(
  WidgetTester tester, {
  FakeListeningService? ears,
}) async {
  final (container, device) = await pumpApp(
    tester,
    prefs: _childPrefs,
    choice: 'Çocuk',
    device: TestDevice(ears: ears),
  );
  container.read(routerProvider).go(Routes.childActivity(ActivityType.calm));
  await _frames(tester);
  // Kalan sayaçlar testten sonra çalışmasın.
  addTearDown(() => tester.pumpWidget(const SizedBox()));
  return (container, device);
}

void main() {
  testWidgets('Bulut kendiliğinden konuşur ve sonra dinler', (tester) async {
    final ears = FakeListeningService();
    final (_, device) = await _openCalm(tester, ears: ears);

    expect(device.speech.spoken.single, contains('Merhaba Deniz'));
    expect(find.text('Masal anlat'), findsOneWidget);
    expect(ears.isListening, isTrue, reason: 'düğmeye basmak gerekmez');
    expect(find.text('Seni dinliyorum'), findsOneWidget);
  });

  testWidgets('çocuğun söylediğine göre konuşmaya devam eder', (tester) async {
    final ears = FakeListeningService();
    final (_, device) = await _openCalm(tester, ears: ears);

    ears.say('masal anlat');
    await _frames(tester);
    expect(device.speech.spoken.last, contains('Hangi masalı'));

    ears.say('kaplumbağa olsun');
    await _frames(tester);
    expect(device.speech.spoken.last, contains('kaplumbağa yavaşça yürüyordu'));

    ears.say('mor');
    await _frames(tester);
    expect(device.speech.spoken.last, contains('Çiçek mordu'));
    expect(ears.isListening, isTrue);
  });

  testWidgets('mikrofon yoksa resimlere dokunarak aynı sohbet yapılır', (
    tester,
  ) async {
    final (_, device) = await _openCalm(tester);
    await tester.tap(find.text('Birlikte oynayalım'));
    await _frames(tester);
    await tester.tap(find.text('Renk bulalım'));
    await _frames(tester);
    await tester.tap(find.text('Buldum'));
    await _frames(tester);
    expect(device.speech.spoken.last, startsWith('Ne güzel buldun.'));
  });

  testWidgets('mikrofon izni ekran açılınca değil, dokununca istenir', (
    tester,
  ) async {
    final ears = FakeListeningService(allowed: false);
    await _openCalm(tester, ears: ears);
    expect(ears.asked, 0);
    expect(ears.isListening, isFalse);

    await tester.tap(find.text('Konuşmak için dokun'));
    await _frames(tester);
    expect(ears.asked, 1);
    expect(ears.isListening, isTrue);
    expect(find.text('Konuşmak için dokun'), findsNothing);
  });

  testWidgets('çocuk susarsa Bulut masal anlatır, sonra susup bekler', (
    tester,
  ) async {
    final ears = FakeListeningService();
    final (_, device) = await _openCalm(tester, ears: ears);

    await _frames(tester, ChildUi.answerPatience.inMilliseconds + 500);
    expect(device.speech.spoken.last, contains('Acele yok'));

    await _frames(tester, ChildUi.answerPatience.inMilliseconds * 8);
    final all = device.speech.spoken.join(' ');
    expect(all, contains('Masal bitti'));
    expect(device.speech.spoken.last, contains('sessizce yanındayım'));
    expect(ears.isListening, isFalse);

    final count = device.speech.spoken.length;
    await _frames(tester, 60000);
    expect(device.speech.spoken, hasLength(count), reason: 'artık susar');
  });

  testWidgets('Bulut\'a dokununca susar, yeniden dokununca konuşur', (
    tester,
  ) async {
    final ears = FakeListeningService();
    final (_, device) = await _openCalm(tester, ears: ears);
    await tester.tap(find.byType(BulutOrb));
    await _frames(tester);
    expect(ears.isListening, isFalse);
    expect(find.text('Konuşalım'), findsOneWidget);

    await tester.tap(find.byType(BulutOrb));
    await _frames(tester);
    expect(device.speech.spoken.last, contains('ne yapalım'));
    expect(ears.isListening, isTrue);
  });

  testWidgets('acısını söyleyen çocuk "evet" deyince Yardım açılır', (
    tester,
  ) async {
    final ears = FakeListeningService();
    await _openCalm(tester, ears: ears);
    ears.say('kolum acıyor');
    await _frames(tester);
    expect(find.text('Yardım iste'), findsOneWidget);
    ears.say('evet');
    await _frames(tester);
    expect(find.text('Yanlışlıkla bastım'), findsOneWidget);
    expect(ears.isListening, isFalse);
  });

  testWidgets('söylenen duygu ebeveyn raporuna bir kez yazılır', (
    tester,
  ) async {
    final ears = FakeListeningService();
    final (container, _) = await _openCalm(tester, ears: ears);
    Future<int> scared() async {
      var count = 0;
      final sub = container
          .read(activityRepositoryProvider)
          .watchEmotions('child_demo')
          .listen(
            (all) =>
                count = all.where((e) => e.emotion == Emotion.scared).length,
          );
      await _frames(tester, 200);
      sub.cancel().ignore();
      return count;
    }

    final before = await scared();
    ears.say('çok korkuyorum');
    await _frames(tester);
    await tester.tap(find.byIcon(Icons.volume_up_rounded).first);
    await _frames(tester);
    expect(await scared(), before + 1);
  });

  testWidgets('ailesi gelirken Bulut haber verir, sohbet sürer', (
    tester,
  ) async {
    final ears = FakeListeningService();
    final (container, device) = await _openCalm(tester, ears: ears);
    final calls = container.read(communicationRepositoryProvider);
    final alert = await calls.raiseAlert('child_demo');
    await _frames(tester);
    await calls.updateAlertStatus(
      'child_demo',
      alert.id,
      AlertStatus.acknowledged,
    );
    await _frames(tester);

    final news = device.speech.spoken.where((s) => s.contains('Ailen geliyor'));
    expect(news, hasLength(1), reason: 'iki ses üst üste binmez');
    expect(find.text('Masal anlat'), findsOneWidget);
    expect(ears.isListening, isTrue);
  });

  testWidgets('ekrandan veya uygulamadan çıkınca dinleme durur', (
    tester,
  ) async {
    final ears = FakeListeningService();
    await _openCalm(tester, ears: ears);
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await _frames(tester);
    expect(ears.isListening, isFalse);

    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await _frames(tester);
    await tester.tap(find.text('Konuşalım'));
    await _frames(tester);
    expect(ears.isListening, isTrue);
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await _frames(tester);
    expect(ears.isListening, isFalse);
  });

  testWidgets('animasyonlar kapalıyken Bulut hareketsiz durur', (tester) async {
    final (container, _) = await _openCalm(tester);
    await container
        .read(childRepositoryProvider)
        .updateSettings(
          'child_demo',
          const ChildSettings(
            allowedFromHour: 0,
            allowedToHour: 24,
            animationsEnabled: false,
          ),
        );
    await _frames(tester);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
