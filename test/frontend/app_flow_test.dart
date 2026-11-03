import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';

import 'package:otizm_destek/frontend/app.dart';

Future<void> pumpApp(WidgetTester tester, Map<String, Object> prefs) async {
  SharedPreferences.setMockInitialValues(prefs);
  final storage = LocalStorage(await SharedPreferences.getInstance());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [localStorageProvider.overrideWithValue(storage)],
      child: const OtizmDestekApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ilk açılışta mod seçimi gösterilir', (tester) async {
    await pumpApp(tester, {});
    expect(find.text('Bu cihazı kim kullanacak?'), findsOneWidget);
  });

  testWidgets('ebeveyn demo hesabıyla giriş yapıp çocuğunu görür', (
    tester,
  ) async {
    await pumpApp(tester, {});

    await tester.tap(find.text('Ebeveyn telefonu'));
    await tester.pumpAndSettle();
    expect(find.text('Ebeveyn Girişi'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'demo@otizm.app');
    await tester.enterText(find.byType(TextField).at(1), '123456');
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();

    expect(find.text('Çocuklarım'), findsOneWidget);
    expect(find.text('Deniz, 6 yaş'), findsOneWidget);
  });

  testWidgets('eşleşmiş çocuk cihazı doğrudan çocuk modunda açılır', (
    tester,
  ) async {
    await pumpApp(tester, {
      'device_mode': 'child',
      'paired_child_id': 'child_demo',
    });

    expect(find.text('Cihazı Eşleştir'), findsNothing);
    // Demo profilde kullanım saatleri 07–21; testin saatine göre ya ana ekran
    // ya da mola ekranı açılır. İkisi de çocuk kabuğunun içindedir.
    final onHome = find.text('Merhaba Deniz').evaluate().isNotEmpty;
    final onBreak = find.text('Mola zamanı').evaluate().isNotEmpty;
    expect(onHome || onBreak, isTrue);
  });
}
