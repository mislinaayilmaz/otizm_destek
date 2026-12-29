import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import '../support/fake_services.dart';
import 'test_app.dart';

void main() {
  final account = find.widgetWithText(TextField, 'E-posta veya telefon');
  final password = find.widgetWithText(TextField, 'Şifre');

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pumpAndSettle();
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(CodeInput),
        matching: find.byType(TextField),
      ),
      code,
    );
    await tester.pumpAndSettle();
  }

  void linkPhone(ProviderContainer container) {
    final db = container.read(mockDatabaseProvider);
    db.parents['parent_demo'] = db.parents['parent_demo']!.copyWith(
      phone: '+905551234567',
    );
  }

  testWidgets('ebeveyn girişinde bütün seçenekler vardır', (tester) async {
    await pumpApp(tester, choice: 'Ebeveyn');
    expect(account, findsOneWidget);
    expect(password, findsOneWidget);
    expect(find.text('Giriş yap'), findsOneWidget);
    expect(find.text('Şifremi unuttum'), findsOneWidget);
    expect(find.textContaining('Kayıt olun'), findsOneWidget);
    expect(find.textContaining('123456'), findsNothing, reason: 'ipucu yok');
  });

  testWidgets('yeni hesap açan ebeveyn PIN belirleyip ana sayfaya girer', (
    tester,
  ) async {
    await pumpApp(tester, choice: 'Ebeveyn');
    await tester.tap(find.textContaining('Kayıt olun'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Ali');
    await tester.enterText(find.byType(TextField).at(1), 'ali@otizm.app');
    await tester.enterText(find.byType(TextField).at(2), 'sifre1234');
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tap(tester, 'Hesap oluştur');
    await typePin(tester, '4826');
    await typePin(tester, '4826');
    expect(find.text('Çocuk ekle'), findsWidgets);
  });

  group('oturum açık ama bu telefonda PIN yok', () {
    Future<void> reopen(WidgetTester tester) async {
      final device = TestDevice()..biometric.available = false;
      device.secrets.values.clear();
      await pumpApp(tester, device: device, signedIn: true, choice: 'Ebeveyn');
    }

    testWidgets('giriş ekranı açılır, e-posta hazır yazılıdır', (tester) async {
      await reopen(tester);
      expect(find.text('Şifremi unuttum'), findsOneWidget);
      expect(find.textContaining('yeniden giriş yapın'), findsOneWidget);
      expect(find.text('demo@otizm.app'), findsOneWidget);
      expect(find.text('PIN\'inizi belirleyin'), findsNothing);

      await tester.enterText(password, 'yanlis');
      await tap(tester, 'Giriş yap');
      expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);

      await tester.enterText(password, '123456');
      await tap(tester, 'Giriş yap');
      expect(find.text('PIN\'inizi belirleyin'), findsOneWidget);
    });
  });

  group('telefonla giriş', () {
    testWidgets('kayıtlı numaraya SMS kodu gelir, şifre sorulmaz', (
      tester,
    ) async {
      final (container, _) = await pumpApp(tester, choice: 'Ebeveyn');
      linkPhone(container);
      await tester.enterText(account, '0555 123 45 67');
      await tester.pumpAndSettle();
      expect(password, findsNothing);

      await tap(tester, 'Kod gönder');
      expect(find.textContaining('+90 5•• ••• •• 67'), findsOneWidget);
      await enterCode(
        tester,
        container.read(mockDatabaseProvider).sentCodes.last.code,
      );
      await tap(tester, 'Giriş yap');
      expect(find.text('Çocuk moduna geç'), findsOneWidget);
    });

    testWidgets('yanlış kod girişi açmaz', (tester) async {
      final (container, _) = await pumpApp(tester, choice: 'Ebeveyn');
      linkPhone(container);
      await tester.enterText(account, '05551234567');
      await tester.pumpAndSettle();
      await tap(tester, 'Kod gönder');
      final sent = container.read(mockDatabaseProvider).sentCodes.last.code;
      await enterCode(tester, sent == '000000' ? '111111' : '000000');
      await tap(tester, 'Giriş yap');
      expect(find.text('Kod hatalı. Tekrar deneyin.'), findsOneWidget);
      expect(container.read(authRepositoryProvider).currentUser, isNull);
    });

    testWidgets('kayıtlı olmayan numaranın kayıtlı olmadığı belli olmaz', (
      tester,
    ) async {
      final (container, _) = await pumpApp(tester, choice: 'Ebeveyn');
      await tester.enterText(account, '0532 000 00 00');
      await tester.pumpAndSettle();
      await tap(tester, 'Kod gönder');
      expect(find.byType(CodeInput), findsOneWidget);
      expect(container.read(mockDatabaseProvider).sentCodes, isEmpty);
    });
  });

  group('şifremi unuttum', () {
    testWidgets('yazılan adres taşınır; e-postadaki bağlantı anlatılır', (
      tester,
    ) async {
      late FakeEmailLinkAuth auth;
      await pumpApp(
        tester,
        choice: 'Ebeveyn',
        overrides: [
          authRepositoryProvider.overrideWith(
            (ref) => auth = FakeEmailLinkAuth(ref.watch(mockDatabaseProvider)),
          ),
        ],
      );
      await tester.enterText(account, 'demo@otizm.app');
      await tap(tester, 'Şifremi unuttum');
      expect(find.text('demo@otizm.app'), findsOneWidget);

      await tap(tester, 'Gönder');
      expect(auth.asked, ['demo@otizm.app']);
      expect(find.textContaining('bağlantıya dokunun'), findsOneWidget);
      expect(find.byType(TextField), findsNothing, reason: 'yapıştırma yok');

      await tap(tester, 'Girişe dön');
      expect(password, findsOneWidget);
    });

    testWidgets('PIN\'ini de şifresini de unutan ebeveyn oraya ulaşır', (
      tester,
    ) async {
      final device = TestDevice()..biometric.available = false;
      await pumpApp(tester, device: device);
      await signInAsDemoParent(tester);
      await tap(tester, 'PIN\'imi unuttum');
      await tap(tester, 'Şifremi unuttum');
      expect(account, findsOneWidget);
      expect(find.text('Gönder'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Ebeveyn alanı'), findsOneWidget);
    });
  });

  testWidgets('kilit ekranından başka hesapla giriş yapılabilir', (
    tester,
  ) async {
    final device = TestDevice()..biometric.available = false;
    final (container, _) = await pumpApp(tester, device: device);
    await signInAsDemoParent(tester);
    await tap(tester, 'Başka hesapla giriş yap');
    await tap(tester, 'Çıkış yap');
    expect(container.read(authRepositoryProvider).currentUser, isNull);
    expect(account, findsOneWidget);
    expect(find.text('demo@otizm.app'), findsNothing);
  });
}
