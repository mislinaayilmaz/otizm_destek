import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';

import 'test_app.dart';

/// Ebeveyn hangi sayfada olursa olsun yardım çağrısını ve bağlanmak isteyen
/// telefonu görmeli.
void main() {
  Future<void> openPage(WidgetTester tester, String card) async {
    await signInAsDemoParent(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text(card),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text(card));
    await tester.pumpAndSettle();
    await tester.tap(find.text(card));
    await tester.pumpAndSettle();
    expect(find.byType(BackButton), findsOneWidget, reason: 'sayfa açık');
  }

  for (final card in ['Raporlar', 'Kısıtlamalar', 'Günlük program']) {
    testWidgets('$card açıkken yardım çağrısı ekrana düşer', (tester) async {
      final (container, device) = await pumpApp(tester);
      await openPage(tester, card);
      await container
          .read(communicationRepositoryProvider)
          .raiseAlert('child_demo');
      await tester.pumpAndSettle();
      expect(find.text('Gördüm, geliyorum'), findsOneWidget);
      expect(device.notifier.shown.last, contains('yardım istiyor'));
    });
  }

  testWidgets('uyarı, ekranda başka hareket olmasa da hemen çizilir', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    await openPage(tester, 'Raporlar');
    expect(tester.binding.hasScheduledFrame, isFalse);
    await container
        .read(communicationRepositoryProvider)
        .raiseAlert('child_demo');
    await tester.idle();
    expect(tester.binding.hasScheduledFrame, isTrue);
  });

  testWidgets('Raporlar açıkken bağlanmak isteyen telefon sorulur', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    container.read(mockDatabaseProvider).autoApproveDevices = false;
    await openPage(tester, 'Raporlar');
    await container
        .read(childRepositoryProvider)
        .requestPairing(MockDatabase.demoPairingCode);
    await tester.pumpAndSettle();
    expect(find.text('Yeni telefon bağlanmak istiyor'), findsOneWidget);
  });

  testWidgets('yeni eklenen çocuğun telefonu, sayfadan çıkmadan sorulur', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    container.read(mockDatabaseProvider).autoApproveDevices = false;
    await signInAsDemoParent(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ekle'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Ada');
    await tester.pump();
    await tester.ensureVisible(find.text('Kaydet ve eşleştirme kodu al'));
    await tester.tap(find.text('Kaydet ve eşleştirme kodu al'));
    await tester.pumpAndSettle();
    final code = tester.widget<SelectableText>(find.byType(SelectableText));
    await container.read(childRepositoryProvider).requestPairing(code.data!);
    await tester.pumpAndSettle();
    expect(find.text('Yeni telefon bağlanmak istiyor'), findsOneWidget);
  });
}
