import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';

import 'test_app.dart';

const childDevice = {
  'paired_child_id': 'child_demo',
  'shared_phone': false,
  'location_setup': 'done',
};

void main() {
  testWidgets('modunu seç: "Üzgün" Bulut ile sohbeti o duyguyla başlatır', (
    tester,
  ) async {
    final (container, device) = await pumpApp(
      tester,
      prefs: childDevice,
      choice: 'Çocuk',
    );

    await tester.tap(find.text('Üzgün'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Üzgün hissettiğini söyledin'), findsOneWidget);
    expect(device.speech.spoken.single, contains('Üzgün hissettiğini'));
    expect(find.text('🫧  Birlikte nefes alalım'), findsOneWidget);

    // Seçilen duygu ebeveyn raporundaki duygu günlüğüne yazılır.
    final emotions = container
        .read(mockDatabaseProvider)
        .emotions['child_demo']!;
    expect(emotions.last.emotion.label, 'Üzgün');
  });

  testWidgets('konuşamayan çocuk resimli cevapla sohbet edebilir', (
    tester,
  ) async {
    final (_, device) = await pumpApp(
      tester,
      prefs: childDevice,
      choice: 'Çocuk',
    );
    await openSection(tester, 'Konuşalım');

    await tester.tap(find.text('Korkuyorum'));
    await tester.pumpAndSettle();
    expect(find.text('Sen: Korkuyorum'), findsOneWidget);
    expect(device.speech.spoken.last, contains('güvendesin'));
  });

  testWidgets('oyunlar: altı oyun listelenir ve oyun yönergeyle açılır', (
    tester,
  ) async {
    final (_, device) = await pumpApp(
      tester,
      prefs: childDevice,
      choice: 'Çocuk',
    );
    await openSection(tester, 'Oyunlar');

    for (final title in [
      'Aynısını Bul',
      'Renkler',
      'Duygular',
      'Sayalım',
      'Sırala',
      'Hafıza',
    ]) {
      expect(find.text(title), findsOneWidget, reason: title);
    }
    await tester.tap(find.text('Renkler'));
    await tester.pumpAndSettle();
    expect(find.textContaining('olanı bul'), findsOneWidget);
    expect(device.speech.spoken.last, contains('olanı bul'));
  });

  testWidgets('videolar listelenir', (tester) async {
    await pumpApp(tester, prefs: childDevice, choice: 'Çocuk');
    await openSection(tester, 'Videolar');
    expect(find.text('Ellerimizi Yıkayalım'), findsOneWidget);
    expect(find.text('Dişlerimizi Fırçalayalım'), findsOneWidget);
  });

  testWidgets(
    'telsiz: aile kanaldayken basılı tutunca konuşur, bırakınca susar',
    (tester) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: childDevice,
        choice: 'Çocuk',
      );
      final parent = container
          .read(walkieServiceProvider)
          .open('child_demo', WalkieRole.parent);
      await parent.join();
      await tester.pumpAndSettle();
      expect(find.text('Ailen telsizde · Konuşmak için dokun'), findsOneWidget);

      await openSection(tester, 'Telsiz');
      expect(find.text('Ailen burada!'), findsOneWidget);
      expect(
        find.text('Ailen telsizde · Konuşmak için dokun'),
        findsNothing,
        reason: 'telsiz ekranında şerit gösterilmez',
      );

      final button =
          tester.getCenter(find.text('Basılı tut ve konuş')) -
          const Offset(0, 100);
      final gesture = await tester.startGesture(button);
      await tester.pump(const Duration(milliseconds: 300));
      expect(parent.state.peerTalking, isTrue);
      expect(find.text('Ailen seni duyuyor'), findsOneWidget);
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 300));
      expect(parent.state.peerTalking, isFalse);

      // Çok kısa dokunuşta mikrofon açık kalmaz.
      await tester.tapAt(button);
      await tester.pump(const Duration(milliseconds: 300));
      expect(parent.state.peerTalking, isFalse);

      // Ailesi konuşurken çocuk araya giremez.
      await parent.startTalking();
      await tester.pump();
      expect(find.text('Ailen konuşuyor'), findsOneWidget);
      final interrupt = await tester.startGesture(button);
      await tester.pump(const Duration(milliseconds: 300));
      expect(parent.state.peerTalking, isFalse);
      await interrupt.up();
      await parent.leave();
      await tester.pumpAndSettle();
      expect(find.text('Ailen birazdan gelir'), findsOneWidget);
    },
  );

  testWidgets('Yardım düğmesi kolay dokunulacak kadar büyük', (tester) async {
    await pumpApp(tester, prefs: childDevice, choice: 'Çocuk');
    final button = tester.getSize(
      find.ancestor(of: find.text('Yardım'), matching: find.byType(InkWell)),
    );
    expect(button.height, greaterThanOrEqualTo(72));
  });
}
