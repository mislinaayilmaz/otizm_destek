import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/mock/mock_communication_repository.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/location_service.dart';

import '../support/fake_services.dart';
import 'test_app.dart';

const _childPrefs = {
  'paired_child_id': 'child_demo',
  'shared_phone': false,
  'location_setup': 'done',
};

/// İnternetsiz telefon: çağrı telefonda bekler, durum değişikliği yazılamaz.
class _OfflineCalls extends MockCommunicationRepository {
  _OfflineCalls(this._db) : super(_db);

  final MockDatabase _db;

  @override
  Future<EmergencyAlert> raiseAlert(
    String childId, {
    double? latitude,
    double? longitude,
  }) async {
    final alert = await super.raiseAlert(childId);
    _setSent(alert, false);
    return alert.copyWith(sent: false);
  }

  void connect() => _setSent(_db.alerts['child_demo']!.last, true);

  void _setSent(EmergencyAlert alert, bool sent) {
    _db.alerts['child_demo'] = [alert.copyWith(sent: sent)];
    _db.notifyChanged();
  }
}

/// Konum servisi geç cevap veren telefon.
class _SlowLocation extends FakeLocationService {
  @override
  Future<LocationFix?> lastKnown() =>
      Future.delayed(const Duration(milliseconds: 400), () => null);
}

Future<(ProviderContainer, TestDevice)> _openOffline(
  WidgetTester tester, {
  String? helpPhone,
}) async {
  final (container, device) = await pumpApp(
    tester,
    prefs: _childPrefs,
    choice: 'Çocuk',
    overrides: [
      communicationRepositoryProvider.overrideWith(
        (ref) => _OfflineCalls(ref.watch(mockDatabaseProvider)),
      ),
    ],
  );
  if (helpPhone != null) {
    await container
        .read(childRepositoryProvider)
        .updateHelpPhone('child_demo', helpPhone);
  }
  await tester.pumpAndSettle();
  await tester.tap(find.text('Yardım'));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
  return (container, device);
}

void main() {
  testWidgets('internet yokken kısa süre sonra "Aileni ara" çıkar ve arar', (
    tester,
  ) async {
    final (_, device) = await _openOffline(tester, helpPhone: '+905551234567');
    expect(find.text('Ailene haber veriyorum…'), findsOneWidget);
    expect(find.text('Ailene haber verdim.'), findsNothing);
    expect(find.text('Aileni ara'), findsNothing);

    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('Ailene henüz ulaşamadım.'), findsOneWidget);
    await tester.tap(find.text('Aileni ara'));
    await tester.pumpAndSettle();
    expect(device.phone.called, ['+905551234567']);
  });

  testWidgets('bağlantı gelince çağrı kendiliğinden gider', (tester) async {
    final (container, _) = await _openOffline(
      tester,
      helpPhone: '+905551234567',
    );
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('Ailene henüz ulaşamadım.'), findsOneWidget);

    (container.read(communicationRepositoryProvider) as _OfflineCalls)
        .connect();
    await tester.pumpAndSettle();
    expect(find.text('Ailene haber verdim.'), findsOneWidget);
    expect(find.text('Aileni ara'), findsNothing);
  });

  testWidgets('numara yoksa çocuk yanındaki büyüğe yönlendirilir', (
    tester,
  ) async {
    await _openOffline(tester);
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    expect(find.text('Aileni ara'), findsNothing);
    expect(find.textContaining('bir büyük'), findsOneWidget);
    expect(find.text('Birlikte nefes alalım'), findsOneWidget);
  });

  testWidgets('bu cihaz arama yapamıyorsa numara ekranda yazar', (
    tester,
  ) async {
    final (_, device) = await _openOffline(tester, helpPhone: '+905551234567');
    device.phone.succeeds = false;
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aileni ara'));
    await tester.pumpAndSettle();
    expect(find.textContaining('+90 555 123 45 67'), findsOneWidget);
  });

  testWidgets('internet yokken de "Yanlışlıkla bastım" ana ekrana döner', (
    tester,
  ) async {
    await _openOffline(tester);
    await tester.tap(find.text('Yanlışlıkla bastım'));
    await tester.pumpAndSettle();
    expect(find.text('Bugün nasıl hissediyorsun?'), findsOneWidget);
  });

  testWidgets('haber gitti ama 1 dakika cevap yoksa "Aileni ara" çıkar', (
    tester,
  ) async {
    final (container, _) = await pumpApp(
      tester,
      prefs: _childPrefs,
      choice: 'Çocuk',
    );
    await container
        .read(childRepositoryProvider)
        .updateHelpPhone('child_demo', '+905551234567');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yardım'));
    await tester.pumpAndSettle();
    expect(find.text('Aileni ara'), findsNothing);

    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();
    expect(find.text('Ailen haberi henüz görmedi.'), findsOneWidget);
    expect(find.text('Aileni ara'), findsOneWidget);
  });

  testWidgets('konum yavaşken basıp hemen çıkılsa da çağrı gider', (
    tester,
  ) async {
    final (container, _) = await pumpApp(
      tester,
      prefs: _childPrefs,
      choice: 'Çocuk',
      device: TestDevice(location: _SlowLocation()),
    );
    await tester.tap(find.text('Yardım'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(
      container.read(mockDatabaseProvider).alerts['child_demo'],
      hasLength(1),
    );
  });

  testWidgets('çağrı gitmeden "Yanlışlıkla bastım" denirse hiç gitmez', (
    tester,
  ) async {
    final (container, _) = await pumpApp(
      tester,
      prefs: _childPrefs,
      choice: 'Çocuk',
      device: TestDevice(location: _SlowLocation()),
    );
    await tester.tap(find.text('Yardım'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Yanlışlıkla bastım'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    final open =
        (container.read(mockDatabaseProvider).alerts['child_demo'] ??
                const <EmergencyAlert>[])
            .where((a) => a.status != AlertStatus.cancelled);
    expect(open, isEmpty);
  });

  testWidgets('küçük ekranda ve büyük yazıda Yardım ekranı taşmaz', (
    tester,
  ) async {
    await _openOffline(tester, helpPhone: '+905551234567');
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(375 * 3, 667 * 3);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
