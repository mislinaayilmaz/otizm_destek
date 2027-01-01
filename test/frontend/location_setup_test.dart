import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/frontend/screens/parent/location/location_sharing.dart';

import '../support/fake_services.dart';
import 'test_app.dart';
import '../support/texts.dart';

/// Eşleşmiş ama konum kurulumu yapılmamış çocuk cihazı.
const _newChildDevice = {
  'paired_child_id': 'child_demo',
  'shared_phone': false,
};

final _setupTitle = find.textContaining('Konum paylaşımı');
final _childHome = find.text('Bugün nasıl hissediyorsun?');

void main() {
  group('çocuk cihazında konum kurulumu', () {
    testWidgets('önce Konum paylaşımı ekranı açılır, Yardım yine çalışır', (
      tester,
    ) async {
      final gps = FakeLocationService(state: LocationAccess.notAsked);
      await pumpApp(
        tester,
        prefs: _newChildDevice,
        choice: 'Çocuk',
        device: TestDevice(location: gps),
      );

      expect(_setupTitle, findsOneWidget);
      expect(find.text('Ebeveyn için'), findsOneWidget);
      expect(find.text('İzinleri ver'), findsOneWidget);
      expect(
        gps.whenInUseRequests,
        0,
        reason: 'izin penceresi kendiliğinden açılmaz',
      );

      await tester.tap(find.text('Yardım'));
      await tester.pumpAndSettle();
      expect(find.text('Ailene haber verdim.'), findsOneWidget);
    });

    testWidgets('mola saatinde eşleşen telefonda da kurulum açılır', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _newChildDevice,
        device: TestDevice(
          location: FakeLocationService(state: LocationAccess.notAsked),
        ),
      );
      await container
          .read(childRepositoryProvider)
          .updateSettings(
            'child_demo',
            const ChildSettings(
              allowedFromHour: 0,
              allowedToHour: 24,
              dailyLimitMinutes: 15,
            ),
          );
      await container
          .read(localStorageProvider)
          .setUsedMinutesOn('child_demo', DateTime.now(), 15);
      await choose(tester, 'Çocuk');
      expect(_setupTitle, findsOneWidget);

      await tester.ensureVisible(find.text('Şimdi değil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Şimdi değil'));
      await tester.pumpAndSettle();
      expect(find.text('Mola zamanı'), findsOneWidget);
    });

    testWidgets(
      'İzinleri ver: izin ve kesin konum istenir, ekran bir daha gelmez',
      (tester) async {
        final gps = FakeLocationService(
          state: LocationAccess.notAsked,
          precise: false,
        );
        final (container, _) = await pumpApp(
          tester,
          prefs: _newChildDevice,
          choice: 'Çocuk',
          device: TestDevice(location: gps),
        );

        await tester.tap(find.text('İzinleri ver'));
        await tester.pumpAndSettle();

        expect(_childHome, findsOneWidget);
        expect(gps.whenInUseRequests, 1);
        expect(gps.preciseRequests, 1, reason: 'Kesin Konum kapalıydı');
        expect(container.read(localStorageProvider).locationSetupDone, isTrue);

        final status = container
            .read(mockDatabaseProvider)
            .statuses['child_demo']!;
        expect(status.locationAccess, LocationAccess.whileInUse);
        expect(status.locationPrecise, isTrue);
        expect(status.sharedPhone, isFalse);
      },
    );

    testWidgets('Şimdi değil: ana ekrana geçer, kurulum kaydedilmez', (
      tester,
    ) async {
      final gps = FakeLocationService(state: LocationAccess.notAsked);
      final (container, _) = await pumpApp(
        tester,
        prefs: _newChildDevice,
        choice: 'Çocuk',
        device: TestDevice(location: gps),
      );

      await tester.ensureVisible(find.text('Şimdi değil'));
      await tester.tap(find.text('Şimdi değil'));
      await tester.pumpAndSettle();

      expect(_childHome, findsOneWidget);
      expect(gps.whenInUseRequests, 0);
      expect(
        container.read(localStorageProvider).locationSetupDone,
        isFalse,
        reason: 'uygulama yeniden açılınca ekran tekrar gelir',
      );
    });

    testWidgets('izin reddedilmişse Ayarları aç düğmesi gösterilir', (
      tester,
    ) async {
      final gps = FakeLocationService(state: LocationAccess.denied);
      await pumpApp(
        tester,
        prefs: _newChildDevice,
        choice: 'Çocuk',
        device: TestDevice(location: gps),
      );

      expect(find.text('Konum izni kapalı'), findsOneWidget);
      await tester.tap(find.text('Ayarları aç'));
      await tester.pumpAndSettle();
      expect(gps.settingsOpened, 1);
    });

    testWidgets('izin zaten verilmişse kurulum kendiliğinden geçilir', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _newChildDevice,
        choice: 'Çocuk',
      );

      expect(_childHome, findsOneWidget);
      expect(container.read(localStorageProvider).locationSetupDone, isTrue);
    });

    testWidgets('kodla eşleşen yeni cihaz kurulum ekranını görür', (
      tester,
    ) async {
      final gps = FakeLocationService(state: LocationAccess.notAsked);
      await pumpApp(tester, device: TestDevice(location: gps));

      await tester.tap(find.text('Çocuk'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '123456');
      await tester.pump();
      await tester.tap(find.text('Eşleştir'));
      await tester.pumpAndSettle();
      // Önce çocuk modundan çıkış PIN'i belirlenir.
      await typePin(tester, '4826');
      await typePin(tester, '4826');

      expect(_setupTitle, findsOneWidget);
    });
  });

  testWidgets(
    'aynı telefonda izin ebeveyn modunda istenir, kurulum ekranı çıkmaz',
    (tester) async {
      final gps = FakeLocationService(state: LocationAccess.notAsked);
      final (container, _) = await pumpApp(
        tester,
        device: TestDevice(location: gps),
      );
      await signInAsDemoParent(tester);

      await tester.tap(find.text('Çocuk moduna geç'));
      await tester.pumpAndSettle();

      expect(_childHome, findsOneWidget);
      expect(_setupTitle, findsNothing);
      expect(gps.whenInUseRequests, 1);
      final status = container
          .read(mockDatabaseProvider)
          .statuses['child_demo']!;
      expect(status.sharedPhone, isTrue);
    },
  );

  group('ebeveyne konum izni açıklaması', () {
    ChildStatus status(
      LocationAccess? access, {
      bool? precise,
      bool shared = false,
    }) => ChildStatus(
      childId: 'c1',
      locationAccess: access,
      locationPrecise: precise,
      sharedPhone: shared,
    );
    String title(ChildStatus? s) => LocationSharing.of(s, turkish).title;

    test('her durum için başlık', () {
      expect(title(null), 'Bilinmiyor');
      expect(title(status(null)), 'Bilinmiyor');
      expect(title(status(LocationAccess.notAsked)), 'İzin henüz verilmedi');
      expect(title(status(LocationAccess.denied)), 'Konum izni kapalı');
      expect(
        title(status(LocationAccess.servicesOff)),
        'Konum Servisleri kapalı',
      );
      expect(
        title(status(LocationAccess.whileInUse, precise: true)),
        'Açık · Kesin',
      );
      expect(
        title(status(LocationAccess.whileInUse, precise: false)),
        'Yaklaşık konum',
      );
      expect(
        title(status(LocationAccess.always, precise: true)),
        'Açık · Kesin',
      );
      expect(
        title(status(LocationAccess.whileInUse, precise: true, shared: true)),
        'Bu telefon',
      );
    });

    testWidgets('Konum sekmesinde izin kapalıysa ne yapılacağı yazar', (
      tester,
    ) async {
      final (container, _) = await pumpApp(tester);
      await signInAsDemoParent(tester);
      await container
          .read(childRepositoryProvider)
          .reportLocationState(
            'child_demo',
            access: LocationAccess.denied,
            precise: null,
            sharedPhone: false,
          );

      await tester.tap(find.text('Konum').last);
      await tester.pumpAndSettle();

      expect(find.text('Konum izni kapalı'), findsOneWidget);
      expect(find.textContaining('Uygulamayı Kullanırken'), findsOneWidget);
    });
  });

  test('eski durum belgesi izin bilgisi olmadan okunur', () {
    final old = ChildStatus.fromMap('c1', {'latitude': 41.0});
    expect(old.locationAccess, isNull);
    expect(old.sharedPhone, isFalse);
    final now = ChildStatus.fromMap('c1', {
      'locationPermission': 'always',
      'locationPrecise': true,
      'sharedPhone': true,
    });
    expect(now.locationAccess, LocationAccess.always);
    expect(now.locationPrecise, isTrue);
    expect(now.sharedPhone, isTrue);
  });
}
