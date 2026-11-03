import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_flow_test.dart' show pumpApp;

Future<void> openChildMode(WidgetTester tester) =>
    pumpApp(tester, {'device_mode': 'child', 'paired_child_id': 'child_demo'});

Finder get lock => find.byIcon(Icons.lock_outline);

/// Kilide [duration] boyunca basılı tutar; gerçek ekrandaki gibi kare kare ilerler.
Future<void> holdLock(WidgetTester tester, Duration duration) async {
  final gesture = await tester.startGesture(tester.getCenter(lock));
  for (
    var t = Duration.zero;
    t < duration;
    t += const Duration(milliseconds: 100)
  ) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('kilide 3 sn basılı tutup PIN girince ebeveyn moduna dönülür', (
    tester,
  ) async {
    await openChildMode(tester);

    await holdLock(tester, const Duration(milliseconds: 3300));

    expect(find.text('Ebeveyn PIN\'i'), findsOneWidget);
    expect(find.textContaining('Varsayılan PIN: 1234'), findsOneWidget);
    for (final digit in ['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    // Demo modunda ebeveyn oturumu yok: ebeveyn girişine gelinir.
    expect(find.text('Ebeveyn Girişi'), findsOneWidget);
  });

  testWidgets('yanlış PIN ile çocuk modunda kalınır', (tester) async {
    await openChildMode(tester);

    await holdLock(tester, const Duration(milliseconds: 3300));

    for (final digit in ['9', '9', '9', '9']) {
      await tester.tap(find.text(digit));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.text('PIN yanlış, tekrar deneyin.'), findsOneWidget);

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(lock, findsOneWidget);
  });

  testWidgets('kısa dokunuşta ipucu çıkar, PIN sorulmaz', (tester) async {
    await openChildMode(tester);

    await tester.tap(lock);
    await tester.pump();

    expect(find.textContaining('3 saniye basılı tutun'), findsOneWidget);
    expect(find.text('Ebeveyn PIN\'i'), findsNothing);
  });

  testWidgets('erken bırakılırsa PIN sorulmaz', (tester) async {
    await openChildMode(tester);

    await holdLock(tester, const Duration(milliseconds: 1500));

    expect(find.text('Ebeveyn PIN\'i'), findsNothing);
    expect(lock, findsOneWidget);
  });
}
