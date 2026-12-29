import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/logic/alert_location.dart';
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

LocationFix _fix(double lat, double lng, {Duration ago = Duration.zero}) =>
    LocationFix(
      latitude: lat,
      longitude: lng,
      at: DateTime.now().subtract(ago),
      accuracyM: 8,
    );

void main() {
  group('Yardım çağrısı konumu beklemez', () {
    testWidgets(
      'GPS 8 saniye sürse de çağrı hemen gider, taze konum sonra yazılır',
      (tester) async {
        final gps = FakeLocationService(
          fresh: _fix(40.99, 29.03),
          delay: const Duration(seconds: 8),
        );
        final (container, _) = await pumpApp(
          tester,
          prefs: _childPrefs,
          choice: 'Çocuk',
          device: TestDevice(location: gps),
        );
        final db = container.read(mockDatabaseProvider);

        await tester.tap(find.text('Yardım'));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();

        final alert = db.alerts['child_demo']!.single;
        expect(alert.status, AlertStatus.active);
        expect(
          alert.hasLocation,
          isFalse,
          reason: 'cihazın bildiği bir konum yoktu; ölçüm beklenmedi',
        );
        expect(find.text('Ailene haber verdim.'), findsOneWidget);

        // Ölçüm bitince anlık duruma yazılır; ebeveyn uyarısı onu gösterir.
        await tester.pump(const Duration(seconds: 9));
        final status = db.statuses['child_demo']!;
        expect(status.latitude, 40.99);
        expect(status.longitude, 29.03);
      },
    );

    testWidgets('yakın zamanda bilinen konum çağrıya eklenir', (tester) async {
      final gps = FakeLocationService(
        last: _fix(40.98, 29.02, ago: const Duration(minutes: 2)),
        delay: const Duration(seconds: 8),
      );
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
        device: TestDevice(location: gps),
      );

      await tester.tap(find.text('Yardım'));
      await tester.pump(const Duration(milliseconds: 600));

      final alert = container
          .read(mockDatabaseProvider)
          .alerts['child_demo']!
          .single;
      expect(alert.latitude, 40.98);
      expect(alert.longitude, 29.02);
      await tester.pump(const Duration(seconds: 9));
    });

    testWidgets('10 dakikadan eski konum çağrıya eklenmez', (tester) async {
      final gps = FakeLocationService(
        last: _fix(40.98, 29.02, ago: const Duration(minutes: 20)),
      );
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
        device: TestDevice(location: gps),
      );

      await tester.tap(find.text('Yardım'));
      await tester.pumpAndSettle();

      final alert = container
          .read(mockDatabaseProvider)
          .alerts['child_demo']!
          .single;
      expect(alert.hasLocation, isFalse);
    });
  });

  group('acil uyarıdaki konum', () {
    final createdAt = DateTime(2026, 12, 7, 14);
    EmergencyAlert alert({double? lat, double? lng}) => EmergencyAlert(
      id: 'a1',
      childId: 'c1',
      status: AlertStatus.active,
      createdAt: createdAt,
      latitude: lat,
      longitude: lng,
    );
    ChildStatus status(DateTime at) => ChildStatus(
      childId: 'c1',
      latitude: 41.5,
      longitude: 29.5,
      locationUpdatedAt: at,
    );

    test('çağrıdan sonra gelen anlık konum daha yeni olduğu için seçilir', () {
      final place = alertLocation(
        alert(lat: 41, lng: 29),
        status(createdAt.add(const Duration(seconds: 5))),
      );
      expect(place?.latitude, 41.5);
    });

    test('anlık konum çağrıdan eskiyse çağrının konumu kalır', () {
      final place = alertLocation(
        alert(lat: 41, lng: 29),
        status(createdAt.subtract(const Duration(minutes: 12))),
      );
      expect(place?.latitude, 41);
    });

    test('çağrıda konum yoksa anlık konum, o da yoksa hiçbiri', () {
      expect(alertLocation(alert(), status(createdAt))?.latitude, 41.5);
      expect(alertLocation(alert(), null), isNull);
    });

    testWidgets('ebeveyn uyarısında Yol tarifi ve konumun yaşı görünür', (
      tester,
    ) async {
      final (container, _) = await pumpApp(tester);
      await signInAsDemoParent(tester);

      await container
          .read(communicationRepositoryProvider)
          .raiseAlert('child_demo', latitude: 40.99, longitude: 29.03);
      await tester.pumpAndSettle();

      expect(find.text('Deniz yardım istiyor'), findsWidgets);
      expect(find.text('Yol tarifi'), findsOneWidget);
      expect(find.text('Haritada aç'), findsOneWidget);
      expect(find.textContaining('Konum: '), findsOneWidget);
    });

    testWidgets('hiç konum yoksa Yol tarifi gösterilmez', (tester) async {
      final (container, _) = await pumpApp(tester);
      container.read(mockDatabaseProvider).statuses.remove('child_demo');
      await signInAsDemoParent(tester);

      await container
          .read(communicationRepositoryProvider)
          .raiseAlert('child_demo');
      await tester.pumpAndSettle();

      expect(find.textContaining('Konum henüz gelmedi.'), findsOneWidget);
      expect(find.text('Yol tarifi'), findsNothing);
      expect(find.widgetWithText(FilledButton, 'Gördüm, geliyorum'), findsOne);
    });
  });

  group('konum kesinliği', () {
    test('eski durum belgesi kesinlik olmadan okunur, yenisi kesinlikle', () {
      final old = ChildStatus.fromMap('c1', {
        'latitude': 41.0,
        'longitude': 29.0,
      });
      expect(old.locationAccuracyM, isNull);
      final now = ChildStatus.fromMap('c1', {
        'latitude': 41.0,
        'longitude': 29.0,
        'locationAccuracyM': 7.6,
      });
      expect(now.locationAccuracyM, 7.6);
      expect(now.toMap()['locationAccuracyM'], 7.6);
    });

    testWidgets('Konum sekmesi ölçümün kesinliğini gösterir', (tester) async {
      final (container, _) = await pumpApp(tester);
      await signInAsDemoParent(tester);
      await container
          .read(childRepositoryProvider)
          .updateLocation('child_demo', 40.99, 29.03, accuracyM: 7.6);

      await tester.tap(find.text('Konum').last);
      await tester.pumpAndSettle();

      expect(find.textContaining('± 8 m'), findsOneWidget);
      expect(find.text('40.99000, 29.03000'), findsOneWidget);
    });
  });
}
