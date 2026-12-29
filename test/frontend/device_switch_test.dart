import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/state/parent_lock_controller.dart';

import 'test_app.dart';

/// Telefon el veya rol değiştirdiğinde eski eşleşme ve açık kilit kalmamalı.
void main() {
  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
  }

  Future<void> tapInSettings(WidgetTester tester, String label) async {
    await tester.scrollUntilVisible(
      find.text(label),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  /// Bu telefon daha önce Deniz için çocuk modunda kullanılmış olsun.
  const usedAsChildPhone = {
    'paired_child_id': 'child_demo',
    'shared_phone': true,
    'location_setup': 'done',
  };

  testWidgets('çıkış yapınca telefondaki çocuk eşleşmesi silinir', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester, prefs: usedAsChildPhone);
    await signInAsDemoParent(tester);
    await openSettings(tester);
    await tapInSettings(tester, 'Çıkış yap');
    await tester.tap(find.widgetWithText(FilledButton, 'Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.text('Giriş yap'), findsOneWidget);

    expect(container.read(localStorageProvider).pairedChildId, isNull);
    expect(container.read(localStorageProvider).sharedPhone, isFalse);
  });

  testWidgets('cihaz türü değişip çocuğun cihazı seçilince yeni kod istenir', (
    tester,
  ) async {
    await pumpApp(tester, prefs: usedAsChildPhone);
    await signInAsDemoParent(tester);
    await openSettings(tester);
    await tapInSettings(tester, 'Cihaz türünü değiştir');
    await tester.tap(find.widgetWithText(FilledButton, 'Değiştir'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Çocuğun cihazı'));
    await tester.pumpAndSettle();
    expect(find.text('Bugün nasıl hissediyorsun?'), findsNothing);
    expect(find.textContaining('kod'), findsWidgets);
  });

  testWidgets('cihaz türü değişince ebeveyn alanı yeniden kilitlenir', (
    tester,
  ) async {
    final (container, device) = await pumpApp(tester);
    await signInAsDemoParent(tester);
    expect(device.biometric.attempts, 1);
    await openSettings(tester);
    await tapInSettings(tester, 'Cihaz türünü değiştir');
    await tester.tap(find.widgetWithText(FilledButton, 'Değiştir'));
    await tester.pumpAndSettle();
    expect(container.read(parentUnlockedProvider), isFalse);

    await tester.tap(find.text('Ebeveyn telefonu'));
    await tester.pumpAndSettle();
    expect(device.biometric.attempts, 2, reason: 'kimlik yeniden sorulmalı');
  });
}
