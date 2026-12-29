import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'test_app.dart';

void main() {
  /// Demo tek telefonda çalıştığı için istekleri kendisi onaylar; burada
  /// iki telefon varmış gibi onay beklenir.
  MockDatabase twoPhones(ProviderContainer container) =>
      container.read(mockDatabaseProvider)..autoApproveDevices = false;

  List<ChildDevice> phonesOf(ProviderContainer container) => [
    ...?container.read(mockDatabaseProvider).devices['child_demo']?.values,
  ];

  group('ebeveyn', () {
    Future<(ProviderContainer, TestDevice)> openSheet(
      WidgetTester tester,
    ) async {
      final (container, device) = await pumpApp(tester);
      twoPhones(container);
      await signInAsDemoParent(tester);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Cihaz eşleştir'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Cihaz eşleştir'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cihaz eşleştir'));
      await tester.pumpAndSettle();
      return (container, device);
    }

    String shownCode(WidgetTester tester) =>
        tester.widget<SelectableText>(find.byType(SelectableText)).data!;

    testWidgets('kod süreli olduğunu söyler ve kopyalanır', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await openSheet(tester);
      expect(find.textContaining('10 dakika'), findsOneWidget);
      await tester.tap(find.text('Kopyala'));
      await tester.pumpAndSettle();
      expect(copied, shownCode(tester));
      expect(find.text('Kopyalandı'), findsOneWidget);
    });

    testWidgets('süresi dolan kod gösterilmez, yenisi istenir', (tester) async {
      await openSheet(tester);
      final first = shownCode(tester);
      await tester.pump(const Duration(minutes: 10, seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text(first), findsNothing);
      await tester.tap(find.text('Yeni kod al'));
      await tester.pumpAndSettle();
      expect(shownCode(tester), isNot(first));
    });

    testWidgets('yeni telefon sayı karşılaştırılarak onaylanır', (
      tester,
    ) async {
      final (container, device) = await openSheet(tester);
      final repo = container.read(childRepositoryProvider);
      final request = (await repo.requestPairing(shownCode(tester)))!;
      await tester.pumpAndSettle();

      expect(find.text('Yeni telefon bağlanmak istiyor'), findsOneWidget);
      expect(find.text(request.checkNumber), findsOneWidget);
      expect(device.notifier.shown.last, contains('telefon'));

      await tester.tap(find.text('Aynı, onayla'));
      await tester.pumpAndSettle();
      final devices = phonesOf(container);
      expect(devices.single.approved, isTrue);
      expect(find.text('Yeni telefon bağlanmak istiyor'), findsNothing);
      expect(find.text('Telefon bağlandı'), findsOneWidget);
    });

    testWidgets('sayı farklıysa telefon reddedilir', (tester) async {
      final (container, _) = await openSheet(tester);
      final repo = container.read(childRepositoryProvider);
      await repo.requestPairing(shownCode(tester));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Farklı, reddet'));
      await tester.pumpAndSettle();
      expect(phonesOf(container), isEmpty);
    });

    testWidgets('bağlı telefon kaldırılabilir', (tester) async {
      final (container, _) = await openSheet(tester);
      final repo = container.read(childRepositoryProvider);
      await repo.requestPairing(shownCode(tester));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aynı, onayla'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaldır'));
      await tester.pumpAndSettle();
      // Yanlışlıkla dokunmaya karşı sorulur.
      await tester.tap(find.text('Kaldır').last);
      await tester.pumpAndSettle();
      expect(phonesOf(container), isEmpty);
    });
  });

  group('çocuğun telefonu', () {
    Future<(ProviderContainer, String)> enterCode(WidgetTester tester) async {
      final (container, _) = await pumpApp(tester);
      twoPhones(container);
      final repo = container.read(childRepositoryProvider);
      final code = await repo.createPairingCode('child_demo');
      await tester.tap(find.text('Bu telefonu çocuğum kullanacak'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), code.code);
      await tester.pump();
      await tester.tap(find.text('Eşleştir'));
      await tester.pump(const Duration(milliseconds: 500));
      final device = phonesOf(container).single;
      return (container, device.checkNumber!);
    }

    testWidgets('onaya kadar bekler, onaylanınca kurulum başlar', (
      tester,
    ) async {
      final (container, number) = await enterCode(tester);
      expect(find.text(number), findsOneWidget);
      expect(find.textContaining('onaylayın'), findsOneWidget);
      expect(container.read(pairedChildIdProvider), isNull);

      await container
          .read(childRepositoryProvider)
          .approveDevice('child_demo', MockDatabase.thisDeviceId);
      await tester.pumpAndSettle();
      expect(container.read(pairedChildIdProvider), 'child_demo');
      expect(find.text('Çıkış PIN\'i belirleyin'), findsOneWidget);
    });

    testWidgets('reddedilirse söyler, yeni kod girilebilir', (tester) async {
      final (container, _) = await enterCode(tester);
      await container
          .read(childRepositoryProvider)
          .removeDevice('child_demo', MockDatabase.thisDeviceId);
      await tester.pumpAndSettle();
      expect(find.textContaining('onaylanmadı'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(container.read(pairedChildIdProvider), isNull);
    });

    testWidgets('vazgeçilirse sonradan gelen onay telefonu bağlamaz', (
      tester,
    ) async {
      final (container, _) = await enterCode(tester);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(phonesOf(container), isEmpty);
      expect(container.read(pairedChildIdProvider), isNull);
    });

    testWidgets('ebeveyn telefonu kaldırınca eşleştirme ekranı açılır', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: {
          'device_mode': 'child',
          'paired_child_id': 'child_demo',
          'location_setup': 'done',
        },
      );
      expect(find.text('Bugün nasıl hissediyorsun?'), findsOneWidget);
      await container
          .read(childRepositoryProvider)
          .removeDevice('child_demo', MockDatabase.thisDeviceId);
      await tester.pumpAndSettle();
      expect(container.read(pairedChildIdProvider), isNull);
      expect(find.text('Cihazı Eşleştir'), findsOneWidget);
    });

    testWidgets('başka işe verilen telefon ebeveynin listesinden düşer', (
      tester,
    ) async {
      final (container, _) = await enterCode(tester);
      final repo = container.read(childRepositoryProvider);
      await repo.approveDevice('child_demo', MockDatabase.thisDeviceId);
      await tester.pumpAndSettle();
      await container.read(pairedChildIdProvider.notifier).unpair();
      await tester.pumpAndSettle();
      expect(phonesOf(container), isEmpty);
    });
  });
}
