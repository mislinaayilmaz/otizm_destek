import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/emergency_alert.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';

import 'test_app.dart';

void main() {
  testWidgets('ilk açılışta mod seçimi gösterilir', (tester) async {
    await pumpApp(tester);
    expect(find.text('Bu cihazı kim kullanacak?'), findsOneWidget);
  });

  group('ebeveyn girişi', () {
    testWidgets('şifreden sonra Face ID ile ebeveyn alanı açılır', (
      tester,
    ) async {
      final (_, device) = await pumpApp(tester);
      await signInAsDemoParent(tester);

      // Hem şifre hem Face ID: kilit ekranı Face ID'yi kendiliğinden ister.
      expect(device.biometric.attempts, 1);
      expect(find.textContaining('Deniz'), findsWidgets);
      expect(find.text('Çocuk moduna geç'), findsOneWidget);
    });

    testWidgets('Face ID yoksa PIN ile açılır', (tester) async {
      final device = TestDevice()..biometric.available = false;
      await pumpApp(tester, device: device);
      await signInAsDemoParent(tester);

      expect(find.text('Ebeveyn alanı'), findsOneWidget);
      for (final digit in ['1', '2', '3', '4']) {
        await tester.tap(find.text(digit));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('Çocuk moduna geç'), findsOneWidget);
    });

    testWidgets('Face ID başarısızsa ebeveyn alanı açılmaz', (tester) async {
      final device = TestDevice()..biometric.succeeds = false;
      await pumpApp(tester, device: device);
      await signInAsDemoParent(tester);

      expect(find.text('Ebeveyn alanı'), findsOneWidget);
      expect(find.text('Çocuk moduna geç'), findsNothing);
    });
  });

  testWidgets('aynı telefonda ebeveyn → çocuk → (Face ID) → ebeveyn', (
    tester,
  ) async {
    final (_, device) = await pumpApp(tester);
    await signInAsDemoParent(tester);

    await tester.tap(find.text('Çocuk moduna geç'));
    await tester.pumpAndSettle();
    expect(find.text('Bugün nasıl hissediyorsun?'), findsOneWidget);
    expect(find.text('Bugün nasıl hissediyorsun?'), findsOneWidget);

    await tester.tap(find.text('Ebeveyn'));
    await tester.pumpAndSettle();
    expect(device.biometric.attempts, 2);
    expect(find.text('Çocuk moduna geç'), findsOneWidget);
  });

  testWidgets('çocuk ebeveyn moduna Face ID olmadan geçemez', (tester) async {
    final device = TestDevice()..biometric.succeeds = false;
    await pumpApp(
      tester,
      device: device,
      prefs: {
        'device_mode': 'child',
        'paired_child_id': 'child_demo',
        'location_setup': 'done',
      },
    );

    await tester.tap(find.text('Ebeveyn'));
    await tester.pumpAndSettle();
    // Face ID olmayınca PIN sorulur; yanlış PIN ile çocuk modunda kalınır.
    expect(find.text('Ebeveyn PIN\'i'), findsOneWidget);
    for (final digit in ['9', '9', '9', '9']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('PIN yanlış, tekrar deneyin.'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(find.text('Bugün nasıl hissediyorsun?'), findsOneWidget);
  });

  testWidgets(
    'Yardım düğmesi ebeveyne çağrı gönderir, ebeveyn "geliyorum" der',
    (tester) async {
      final (container, device) = await pumpApp(
        tester,
        prefs: {
          'device_mode': 'child',
          'paired_child_id': 'child_demo',
          'location_setup': 'done',
        },
      );

      await tester.tap(find.text('Yardım'));
      await tester.pumpAndSettle();
      expect(find.text('Ailene haber verdim.'), findsOneWidget);

      // Test ortamında akış beklemek yerine demo veritabanına doğrudan bakılır.
      final alert = container
          .read(mockDatabaseProvider)
          .alerts['child_demo']!
          .single;
      expect(alert.status, AlertStatus.active);
      expect(alert.hasLocation, isTrue);

      // Ebeveyn telefonundan "Gördüm, geliyorum".
      container
          .read(communicationRepositoryProvider)
          .updateAlertStatus('child_demo', alert.id, AlertStatus.acknowledged);
      await tester.pumpAndSettle();
      expect(find.text('Ailen geliyor! 💛'), findsOneWidget);
      expect(
        device.speech.spoken,
        hasLength(2),
        reason: 'her durum bir kez söylenir',
      );
      expect(device.speech.spoken.last, contains('Ailen geliyor'));
    },
  );

  testWidgets('giriş ekranında geri tuşu mod seçimine döner, şifre ipucu yok', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('Ebeveyn telefonu'));
    await tester.pumpAndSettle();

    expect(find.textContaining('123456'), findsNothing);
    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    expect(find.text('Bu cihazı kim kullanacak?'), findsOneWidget);
  });

  testWidgets('çıkış yapmadan önce onay sorulur', (tester) async {
    await pumpApp(tester);
    await signInAsDemoParent(tester);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();

    final logout = find.text('Çıkış yap');
    await tester.scrollUntilVisible(
      logout,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(logout);
    await tester.pumpAndSettle();
    expect(
      find.text('Çıkış yapmak istediğinize emin misiniz?'),
      findsOneWidget,
    );

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(
      find.text('Ebeveyn girişi'),
      findsNothing,
      reason: 'vazgeçince çıkılmaz',
    );

    await tester.tap(logout);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.text('Ebeveyn girişi'), findsOneWidget);
  });

  testWidgets('çocuk ekranında yalnızca Yardım düğmesi var', (tester) async {
    await pumpApp(
      tester,
      prefs: {
        'device_mode': 'child',
        'paired_child_id': 'child_demo',
        'location_setup': 'done',
      },
    );
    expect(find.text('Yardım'), findsOneWidget);
    expect(find.text('Sakinleş'), findsNothing);
  });

  testWidgets('ebeveyn telsizi: geri tuşu var, çocuk yokken bekler', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAsDemoParent(tester);
    await tester.tap(find.text('Telsiz').last);
    await tester.pumpAndSettle();
    expect(find.text('Deniz henüz telsizde değil'), findsOneWidget);
    expect(find.text('Bekleniyor'), findsOneWidget);

    await tester.tap(find.byTooltip('Ana sayfa'));
    await tester.pumpAndSettle();
    expect(find.text('Çocuk moduna geç'), findsOneWidget);
  });
}
