import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';

import 'test_app.dart';

void main() {
  FilledButton save(WidgetTester tester) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Kaydet'));

  /// Kart, selam iki satıra sığınca (ör. "İyi akşamlar") ekranın altında kalabilir.
  Future<void> openReminder(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Yardım numarası ekleyin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yardım numarası ekleyin'));
  }

  testWidgets('ebeveyn ana sayfadan yardım numarasını kaydeder', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    await signInAsDemoParent(tester);

    await openReminder(tester);
    await tester.pumpAndSettle();
    expect(save(tester).onPressed, isNull, reason: 'boşken kaydedilemez');

    // Harf ve fazla rakam yazılamaz.
    await tester.enterText(find.byType(TextField), 'a0555 123 45 67 899');
    await tester.pump();
    expect(find.text('0555 123 45 67'), findsOneWidget);
    expect(save(tester).onPressed, isNotNull);
    await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
    await tester.pumpAndSettle();

    expect(
      container.read(mockDatabaseProvider).children['child_demo']!.helpPhone,
      '+905551234567',
    );
    expect(find.text('Yardım numarası ekleyin'), findsNothing);
  });

  testWidgets('geçersiz numara kaydedilemez', (tester) async {
    await pumpApp(tester);
    await signInAsDemoParent(tester);
    await openReminder(tester);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0212123');
    await tester.pump();
    expect(save(tester).onPressed, isNull);
  });

  testWidgets('Ayarlar\'da numara görünür, değişmeden Kaydet kapalıdır', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    await container
        .read(childRepositoryProvider)
        .updateHelpPhone('child_demo', '+905551234567');
    await signInAsDemoParent(tester);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('+90 555 123 45 67'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('+90 555 123 45 67'));
    await tester.pumpAndSettle();
    expect(save(tester).onPressed, isNull, reason: 'değişiklik yok');
    await tester.enterText(find.byType(TextField), '05551234568');
    await tester.pump();
    expect(save(tester).onPressed, isNotNull);
  });

  test('numara belgede saklanır, eski belgelerde boştur', () {
    const child = ChildProfile(
      id: 'c',
      parentIds: ['p'],
      name: 'Deniz',
      age: 7,
      avatar: '🙂',
      helpPhone: '+905551234567',
    );
    expect(
      ChildProfile.tryFromMap('c', child.toMap())!.helpPhone,
      child.helpPhone,
    );
    final old = child.toMap()..remove('helpPhone');
    expect(ChildProfile.tryFromMap('c', old)!.helpPhone, isNull);
  });
}
