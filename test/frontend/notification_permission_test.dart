import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

/// Bildirim izni ilk yardım çağrısı gelmeden, açıklanarak istenir.
void main() {
  const askTitle = 'Yardım çağrısını kaçırmayın';
  const offTitle = 'Bildirimler kapalı';

  testWidgets('ebeveyn ilk girdiğinde izin açıklanarak istenir', (
    tester,
  ) async {
    final device = TestDevice();
    device.notifier.allowed = false;
    await pumpApp(tester, device: device);
    await signInAsDemoParent(tester);

    expect(find.text(askTitle), findsOneWidget);
    expect(device.notifier.requests, 0, reason: 'önce açıklama görünür');

    await tester.tap(find.text('İzin ver'));
    await tester.pumpAndSettle();
    expect(device.notifier.requests, 1);
    expect(find.text(askTitle), findsNothing);
    expect(find.text(offTitle), findsNothing);
  });

  testWidgets('izin verilmezse ana sayfada uyarı kalır, pencere tekrarlanmaz', (
    tester,
  ) async {
    final device = TestDevice();
    device.notifier
      ..allowed = false
      ..willAllow = false;
    await pumpApp(tester, device: device);
    await signInAsDemoParent(tester);
    await tester.tap(find.text('Şimdi değil'));
    await tester.pumpAndSettle();
    expect(device.notifier.requests, 0);
    expect(find.text(offTitle), findsOneWidget);

    // Sekme değiştirip dönünce pencere yeniden açılmaz.
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana Sayfa'));
    await tester.pumpAndSettle();
    expect(find.text(askTitle), findsNothing);

    // Karta dokununca izin sorulur; iPhone reddederse Ayarlar açılır.
    await tester.tap(find.text(offTitle));
    await tester.pumpAndSettle();
    expect(device.notifier.requests, 1);
    expect(device.notifier.settingsOpened, 1);
  });

  testWidgets('izin varsa hiçbir şey sorulmaz', (tester) async {
    final (_, device) = await pumpApp(tester);
    await signInAsDemoParent(tester);
    expect(find.text(askTitle), findsNothing);
    expect(find.text(offTitle), findsNothing);
    expect(device.notifier.requests, 0);
  });

  testWidgets('izin iPhone Ayarlar\'dan açılınca uyarı kalkar', (tester) async {
    final device = TestDevice();
    device.notifier.allowed = false;
    await pumpApp(
      tester,
      device: device,
      prefs: {'notifications_explained': true},
    );
    await signInAsDemoParent(tester);
    expect(find.text(offTitle), findsOneWidget);

    device.notifier.allowed = true;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.text(offTitle), findsNothing);
  });
}
