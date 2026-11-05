import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'test_app.dart';

void main() {
  /// Demo modunda "gönderilen" son kod (gerçekte SMS / e-posta).
  String lastCode(container) =>
      container.read(mockDatabaseProvider).sentCodes.last.code as String;

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(
      find.descendant(
        of: find.byType(CodeInput),
        matching: find.byType(TextField),
      ),
      code,
    );
    await tester.pump();
  }

  testWidgets('şifremi unuttum: e-postaya kod gelir, yeni şifreyle girilir', (
    tester,
  ) async {
    final (container, device) = await pumpApp(tester);
    await tester.tap(find.text('Ebeveyn telefonu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Şifremi unuttum'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'demo@otizm.app');
    await tester.tap(find.text('Kod gönder'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('d••o@otizm.app'),
      findsOneWidget,
      reason: 'adres maskeli',
    );
    expect(device.notifier.shown.last, contains('e-posta'));

    await enterCode(tester, lastCode(container));
    await tester.enterText(
      find.widgetWithText(TextField, 'Yeni şifre'),
      'yeniSifre1',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Yeni şifre (tekrar)'),
      'yeniSifre1',
    );
    await tester.tap(find.text('Şifreyi değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Şifreniz değiştirildi'), findsOneWidget);
    await tester.tap(find.text('Giriş yap').last);
    await tester.pumpAndSettle();

    // Eski şifre artık geçmez, yenisi geçer.
    await tester.enterText(find.byType(TextField).at(0), 'demo@otizm.app');
    await tester.enterText(find.byType(TextField).at(1), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), 'yeniSifre1');
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await tester.pumpAndSettle();
    expect(find.text('Çocuk moduna geç'), findsOneWidget);
  });

  testWidgets('yanlış kod kabul edilmez', (tester) async {
    final (container, _) = await pumpApp(tester);
    await tester.tap(find.text('Ebeveyn telefonu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Şifremi unuttum'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'demo@otizm.app');
    await tester.tap(find.text('Kod gönder'));
    await tester.pumpAndSettle();

    final wrong = lastCode(container) == '000000' ? '111111' : '000000';
    await enterCode(tester, wrong);
    await tester.enterText(
      find.widgetWithText(TextField, 'Yeni şifre'),
      'yeniSifre1',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Yeni şifre (tekrar)'),
      'yeniSifre1',
    );
    await tester.tap(find.text('Şifreyi değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Kod hatalı. Tekrar deneyin.'), findsOneWidget);
  });

  testWidgets('bilgilerim: telefon SMS koduyla doğrulanınca eklenir', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    await signInAsDemoParent(tester);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bilgilerimi güncelle'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Telefon'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Cep telefonu'),
      '0555 123 45 67',
    );
    await tester.tap(find.text('Kod gönder'));
    await tester.pumpAndSettle();
    await enterCode(tester, lastCode(container));
    await tester.tap(find.text('Doğrula'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('+90 555 123 45 67 · doğrulandı'),
      findsOneWidget,
    );
    expect(
      container.read(mockDatabaseProvider).parents['parent_demo']!.phone,
      '+905551234567',
    );
  });

  testWidgets('şifremi unuttum: doğrulanmış telefona SMS kodu gelir', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    final db = container.read(mockDatabaseProvider);
    db.parents['parent_demo'] = db.parents['parent_demo']!.copyWith(
      phone: '+905551234567',
    );

    await tester.tap(find.text('Ebeveyn telefonu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Şifremi unuttum'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Telefon'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '05551234567');
    await tester.tap(find.text('Kod gönder'));
    await tester.pumpAndSettle();
    expect(find.textContaining('+90 5•• ••• •• 67'), findsOneWidget);

    await enterCode(tester, lastCode(container));
    await tester.enterText(
      find.widgetWithText(TextField, 'Yeni şifre'),
      'telefon123',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Yeni şifre (tekrar)'),
      'telefon123',
    );
    await tester.tap(find.text('Şifreyi değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Şifreniz değiştirildi'), findsOneWidget);
    expect(db.passwordsByEmail['demo@otizm.app'], 'telefon123');
  });

  testWidgets('kayıtlı olmayan numaraya kod gitmez ama ekran aynı görünür', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    await tester.tap(find.text('Ebeveyn telefonu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Şifremi unuttum'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Telefon'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0532 000 00 00');
    await tester.tap(find.text('Kod gönder'));
    await tester.pumpAndSettle();

    expect(find.textContaining('+90 5•• ••• •• 00'), findsOneWidget);
    expect(find.byType(CodeInput), findsOneWidget);
    expect(container.read(mockDatabaseProvider).sentCodes, isEmpty);
  });

  testWidgets('bilgilerim: şifre değişikliği mevcut şifreyi ister', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    await signInAsDemoParent(tester);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bilgilerimi güncelle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Şifre'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Mevcut şifre'),
      'yanlis',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Yeni şifre'),
      'yeniSifre1',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Yeni şifre (tekrar)'),
      'yeniSifre1',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Şifreyi değiştir'));
    await tester.pumpAndSettle();
    expect(find.text('Mevcut şifre hatalı.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Mevcut şifre'),
      '123456',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Şifreyi değiştir'));
    await tester.pumpAndSettle();
    expect(
      container.read(mockDatabaseProvider).passwordsByEmail['demo@otizm.app'],
      'yeniSifre1',
    );
  });
}
