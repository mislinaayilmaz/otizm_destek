import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';

import 'test_app.dart';

const sharedPhone = {
  'device_mode': 'child',
  'paired_child_id': 'child_demo',
  'shared_phone': true,
};
const childOwnPhone = {
  'device_mode': 'child',
  'paired_child_id': 'child_demo',
  'location_setup': 'done',
};

void main() {
  Future<void> typeWrong(WidgetTester tester, int times) async {
    for (var i = 0; i < times; i++) {
      await typePin(tester, '1111');
    }
  }

  testWidgets('ilk girişte ebeveyn kendi PIN\'ini belirler', (tester) async {
    final device = TestDevice()..biometric.available = false;
    device.secrets.values.clear();
    await pumpApp(tester, device: device);
    await signInAsDemoParent(tester);

    expect(find.text('PIN\'inizi belirleyin'), findsOneWidget);
    await typePin(tester, '1234');
    expect(find.textContaining('kolay tahmin edilir'), findsOneWidget);

    await typePin(tester, '4826');
    expect(find.text('PIN\'inizi bir kez daha girin'), findsOneWidget);
    await typePin(tester, '4827');
    expect(find.textContaining('aynı değil'), findsOneWidget);

    await typePin(tester, '4826');
    await typePin(tester, '4826');
    expect(find.text('Çocuk moduna geç'), findsOneWidget);
    expect(device.secrets.values['parent_pin_parent_demo'], '4826');
  });

  testWidgets('oturum açık ama PIN yoksa önce hesap şifresi sorulur', (
    tester,
  ) async {
    final device = TestDevice()..biometric.available = false;
    device.secrets.values.clear();
    final (container, _) = await pumpApp(
      tester,
      device: device,
      prefs: {'device_mode': 'parent'},
    );
    // Uygulama yeniden açılmış gibi: oturum var, şifre bu açılışta girilmedi.
    await container
        .read(authRepositoryProvider)
        .signIn(email: 'demo@otizm.app', password: '123456');
    await tester.pumpAndSettle();
    expect(find.text('PIN\'inizi belirleyin'), findsNothing);

    await tester.tap(find.text('Hesap şifremi gir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'yanlis');
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(find.text('Mevcut şifre hatalı.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(find.text('PIN\'inizi belirleyin'), findsOneWidget);
  });

  testWidgets('5 yanlış PIN\'den sonra doğru PIN de beklemeden açmaz', (
    tester,
  ) async {
    final device = TestDevice()..biometric.available = false;
    await pumpApp(tester, device: device);
    await signInAsDemoParent(tester);
    await typeWrong(tester, 5);
    expect(find.textContaining('Çok fazla yanlış deneme'), findsOneWidget);
    await typePin(tester, testPin);
    expect(find.text('Çocuk moduna geç'), findsNothing);
  });

  testWidgets('PIN\'imi unuttum: hesap şifresiyle yeni PIN belirlenir', (
    tester,
  ) async {
    final device = TestDevice()..biometric.available = false;
    await pumpApp(tester, device: device);
    await signInAsDemoParent(tester);
    await tester.tap(find.text('PIN\'imi unuttum'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456');
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    await typePin(tester, '4826');
    await typePin(tester, '4826');
    expect(find.text('Çocuk moduna geç'), findsOneWidget);
    expect(device.secrets.values['parent_pin_parent_demo'], '4826');
  });

  testWidgets('Ayarlar\'da PIN değişirken önce eski PIN sorulur', (
    tester,
  ) async {
    final (_, device) = await pumpApp(tester);
    await signInAsDemoParent(tester);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Ebeveyn PIN\'ini değiştir'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ebeveyn PIN\'ini değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Şimdiki PIN\'iniz'), findsOneWidget);

    await typePin(tester, '1111');
    expect(find.text('PIN yanlış, tekrar deneyin.'), findsOneWidget);
    await typePin(tester, testPin);
    await typePin(tester, '4826');
    await typePin(tester, '4826');
    expect(find.byType(AlertDialog), findsNothing);
    expect(device.secrets.values['parent_pin_parent_demo'], '4826');
  });

  testWidgets('çocuğun kendi telefonunda Face ID çocuk modundan çıkarmaz', (
    tester,
  ) async {
    final (_, device) = await pumpApp(tester, prefs: childOwnPhone);
    await tester.tap(find.text('Ebeveyn'));
    await tester.pumpAndSettle();
    expect(device.biometric.attempts, 0, reason: 'yüz çocuğunki olabilir');
    await typePin(tester, testPin);
    expect(find.text('Giriş yap'), findsOneWidget);
  });

  testWidgets('ebeveyn hesabı açık kalsa da çocuğun telefonunda PIN istenir', (
    tester,
  ) async {
    final (container, device) = await pumpApp(tester, prefs: childOwnPhone);
    await container
        .read(authRepositoryProvider)
        .signIn(email: 'demo@otizm.app', password: '123456');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ebeveyn'));
    await tester.pumpAndSettle();
    expect(device.biometric.attempts, 0);
    expect(find.text('Ebeveyn PIN\'i'), findsOneWidget);
  });

  testWidgets('çocuğun telefonunda PIN unutulursa ebeveyn hesabı sorulur', (
    tester,
  ) async {
    await pumpApp(tester, prefs: childOwnPhone);
    await tester.tap(find.text('Ebeveyn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('PIN\'imi unuttum'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'demo@otizm.app');
    await tester.enterText(find.byType(TextField).at(1), 'yanlis');
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
    expect(find.text('Çocuk moduna geç'), findsNothing);

    await tester.enterText(find.byType(TextField).at(1), '123456');
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(find.text('Çocuk moduna geç'), findsOneWidget);
  });

  testWidgets('aynı telefonda çocuk modundan Face ID ile çıkılır', (
    tester,
  ) async {
    final (container, device) = await pumpApp(tester, prefs: sharedPhone);
    await container
        .read(authRepositoryProvider)
        .signIn(email: 'demo@otizm.app', password: '123456');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ebeveyn'));
    await tester.pumpAndSettle();
    expect(device.biometric.attempts, 1);
    expect(find.text('Çocuk moduna geç'), findsOneWidget);
  });

  testWidgets('yeni eşleşen çocuk telefonunda önce çıkış PIN\'i belirlenir', (
    tester,
  ) async {
    final (_, device) = await pumpApp(tester);
    await tester.tap(find.text('Çocuğun cihazı'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    await tester.tap(find.text('Eşleştir'));
    await tester.pumpAndSettle();

    expect(find.text('Çıkış PIN\'i belirleyin'), findsOneWidget);
    await typePin(tester, '4826');
    await typePin(tester, '4826');
    expect(find.text('Çıkış PIN\'i belirleyin'), findsNothing);
    expect(device.secrets.values['parent_pin_cihaz'], '4826');
  });
}
