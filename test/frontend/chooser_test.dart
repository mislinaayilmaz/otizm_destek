import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/child_settings.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';
import 'package:otizm_destek/backend/state/parent_lock_controller.dart';

import 'test_app.dart';

/// İlk ekran: uygulama her açıldığında "Çocuk mu, ebeveyn mi?" sorulur.
void main() {
  const question = 'Kim kullanacak?';
  const childHome = 'Bugün nasıl hissediyorsun?';
  const parentHome = 'Çocuk moduna geç';

  const childOwnPhone = {
    // Eski sürüm son modu saklıyordu; artık dikkate alınmaz.
    'device_mode': 'child',
    'paired_child_id': 'child_demo', 'shared_phone': false,
    'location_setup': 'done',
  };
  const sharedPhone = {
    'device_mode': 'child',
    'paired_child_id': 'child_demo',
    'shared_phone': true,
  };

  Future<void> goBack(WidgetTester tester) async {
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  Future<void> addChild(ProviderContainer container, String name) async {
    final children = container.read(childRepositoryProvider);
    final child = await children.addChild(
      parentId: container.read(authControllerProvider)!.id,
      name: name,
      age: 6,
      avatar: '🐰',
    );
    // Test hangi saatte çalışırsa çalışsın mola ekranı çıkmasın.
    await children.updateSettings(
      child.id,
      const ChildSettings(allowedFromHour: 0, allowedToHour: 24),
    );
  }

  testWidgets('uygulama kimin kullanacağını sorarak açılır', (tester) async {
    await pumpApp(tester);
    expect(find.text(question), findsOneWidget);
    expect(find.text('Çocuk'), findsOneWidget);
    expect(find.text('Ebeveyn'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing, reason: 'ilk ekran');
  });

  testWidgets('en son çocuk modunda kapatılmış olsa da yine sorar', (
    tester,
  ) async {
    await pumpApp(tester, prefs: sharedPhone, signedIn: true);
    expect(find.text(question), findsOneWidget);
    expect(find.text(childHome), findsNothing);
  });

  group('eski sürümden kalan kayıt (kimin telefonu olduğu yazmıyor)', () {
    const oldRecord = {'paired_child_id': 'child_demo'};

    testWidgets('Ebeveyn PIN penceresini değil giriş ekranını açar', (
      tester,
    ) async {
      await pumpApp(tester, prefs: oldRecord, choice: 'Ebeveyn');
      expect(find.text('Şifremi unuttum'), findsOneWidget);
      expect(find.textContaining('Kayıt olun'), findsOneWidget);
    });

    testWidgets('ebeveyn giriş yapınca Çocuk doğrudan açılır', (tester) async {
      final device = TestDevice();
      device.secrets.values.remove('parent_pin_cihaz');
      await pumpApp(
        tester,
        device: device,
        prefs: oldRecord,
        signedIn: true,
        choice: 'Çocuk',
      );
      expect(find.text(childHome), findsOneWidget);
    });
  });

  group('Çocuk', () {
    testWidgets('çocuğun kendi telefonunda doğrudan açılır', (tester) async {
      await pumpApp(tester, prefs: childOwnPhone);
      await choose(tester, 'Çocuk');
      expect(find.text(childHome), findsOneWidget);
    });

    testWidgets('ebeveynin telefonunda şifre ve Face ID sormadan açılır', (
      tester,
    ) async {
      final (_, device) = await pumpApp(
        tester,
        prefs: sharedPhone,
        signedIn: true,
      );
      await choose(tester, 'Çocuk');
      expect(find.text(childHome), findsOneWidget);
      expect(device.biometric.attempts, 0);
    });

    testWidgets('tek çocuk varsa ilk seferde de doğrudan açılır', (
      tester,
    ) async {
      final (container, _) = await pumpApp(tester, signedIn: true);
      await choose(tester, 'Çocuk');
      expect(find.text(childHome), findsOneWidget);
      expect(container.read(pairedChildIdProvider), 'child_demo');
    });

    testWidgets('birden fazla çocuk varsa hangisi olduğu sorulur', (
      tester,
    ) async {
      final (container, _) = await pumpApp(tester, signedIn: true);
      await addChild(container, 'Ece');
      await tester.pumpAndSettle();
      await choose(tester, 'Çocuk');
      expect(find.text(childHome), findsNothing);
      await tester.tap(find.text('Ece'));
      await tester.pumpAndSettle();
      expect(find.text(childHome), findsOneWidget);
      expect(container.read(pairedChildIdProvider), isNot('child_demo'));
    });

    testWidgets('son kullanan çocuk bir daha sorulmaz', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: sharedPhone,
        signedIn: true,
      );
      await addChild(container, 'Ece');
      await tester.pumpAndSettle();
      await choose(tester, 'Çocuk');
      expect(find.text(childHome), findsOneWidget);
      expect(container.read(pairedChildIdProvider), 'child_demo');
    });

    testWidgets('kimse giriş yapmamışsa eşleştirme kodu istenir', (
      tester,
    ) async {
      await pumpApp(tester);
      await choose(tester, 'Çocuk');
      expect(find.text('Eşleştir'), findsOneWidget);
      await goBack(tester);
      expect(find.text(question), findsOneWidget);
    });

    testWidgets('ebeveynin oturumu kapanmışsa önce giriş istenir', (
      tester,
    ) async {
      // Oturumsuz çocuk modunda Yardım çalışmaz; öyle bir ekran açılmamalı.
      await pumpApp(tester, prefs: sharedPhone);
      await choose(tester, 'Çocuk');
      expect(find.text(childHome), findsNothing);
      expect(find.textContaining('ebeveyn giriş yapmalı'), findsOneWidget);
    });

    testWidgets('başka hesabın çocuğu açılmaz', (tester) async {
      final (container, _) = await pumpApp(tester, prefs: sharedPhone);
      await container
          .read(authRepositoryProvider)
          .register(name: 'Ali', email: 'ali@otizm.app', password: 'sifre1234');
      await tester.pumpAndSettle();
      await choose(tester, 'Çocuk');
      expect(find.text(childHome), findsNothing);
      expect(find.textContaining('çocuk eklenmemiş'), findsOneWidget);
    });
  });

  group('Ebeveyn', () {
    testWidgets('ilk kullanımda giriş, kayıt ve şifre yenileme çıkar', (
      tester,
    ) async {
      await pumpApp(tester);
      await choose(tester, 'Ebeveyn');
      expect(find.text('E-posta veya telefon'), findsOneWidget);
      expect(find.text('Giriş yap'), findsOneWidget);
      expect(find.text('Şifremi unuttum'), findsOneWidget);
      expect(find.textContaining('Kayıt olun'), findsOneWidget);
      await goBack(tester);
      expect(find.text(question), findsOneWidget);
    });

    testWidgets('bir kez giriş yaptıktan sonra Face ID yeter', (tester) async {
      final (_, device) = await pumpApp(tester, signedIn: true);
      await choose(tester, 'Ebeveyn');
      expect(device.biometric.attempts, 1);
      expect(find.text(parentHome), findsOneWidget);
    });

    testWidgets('PIN hiç belirlenmemişse de Face ID yeter, PIN sonra istenir', (
      tester,
    ) async {
      final device = TestDevice();
      device.secrets.values.clear();
      await pumpApp(tester, device: device, signedIn: true);
      await choose(tester, 'Ebeveyn');
      expect(find.text('PIN\'inizi belirleyin'), findsOneWidget);
      expect(find.text('Giriş yap'), findsNothing);
    });

    testWidgets('kilit ekranından seçime dönülür', (tester) async {
      final device = TestDevice()..biometric.available = false;
      await pumpApp(tester, device: device, signedIn: true);
      await choose(tester, 'Ebeveyn');
      expect(find.text('Ebeveyn alanı'), findsOneWidget);
      await goBack(tester);
      expect(find.text(question), findsOneWidget);
    });

    testWidgets('yeniden giriş istenirken çocuğun modu çalışmayı sürdürür', (
      tester,
    ) async {
      final device = TestDevice()..biometric.succeeds = false;
      device.secrets.values.clear();
      final (container, _) = await pumpApp(
        tester,
        device: device,
        prefs: sharedPhone,
        signedIn: true,
      );
      await choose(tester, 'Ebeveyn');
      expect(find.text('Şifremi unuttum'), findsOneWidget);
      expect(find.text('demo@otizm.app'), findsOneWidget);
      expect(container.read(authControllerProvider), isNotNull);

      await goBack(tester);
      await choose(tester, 'Çocuk');
      expect(find.text(childHome), findsOneWidget);
    });

    testWidgets('şifre girilip PIN belirlenmeden çıkılırsa hak sürmez', (
      tester,
    ) async {
      final device = TestDevice()..biometric.available = false;
      device.secrets.values.clear();
      await pumpApp(tester, device: device);
      await signInAsDemoParent(tester);
      expect(find.text('PIN\'inizi belirleyin'), findsOneWidget);

      // Telefonu şimdi çocuk alsa kendi PIN'ini belirleyememeli.
      await goBack(tester);
      await choose(tester, 'Ebeveyn');
      expect(find.text('PIN\'inizi belirleyin'), findsNothing);
      expect(find.text('Giriş yap'), findsOneWidget);
    });

    testWidgets('çocuğun kendi telefonunda önce PIN sorulur', (tester) async {
      final (_, device) = await pumpApp(tester, prefs: childOwnPhone);
      await choose(tester, 'Ebeveyn');
      expect(device.biometric.attempts, 0, reason: 'yüz çocuğunki olabilir');
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(find.text(question), findsOneWidget);

      await choose(tester, 'Ebeveyn');
      await typePin(tester, testPin);
      expect(find.text('Giriş yap'), findsOneWidget);
    });

    testWidgets('çocuğun telefonunda yeniden kilitlenince de yüz sorulmaz', (
      tester,
    ) async {
      final (container, device) = await pumpApp(
        tester,
        prefs: childOwnPhone,
        signedIn: true,
      );
      await choose(tester, 'Ebeveyn');
      await typePin(tester, testPin);
      expect(find.text(parentHome), findsOneWidget);
      container.read(parentUnlockedProvider.notifier).lock();
      await tester.pumpAndSettle();
      expect(find.text('Ebeveyn alanı'), findsOneWidget);
      expect(device.biometric.attempts, 0);
    });
  });
}
