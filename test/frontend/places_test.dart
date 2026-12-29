import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/frontend/widgets/app_map.dart';

import '../support/fake_services.dart';
import 'test_app.dart';

const _home = SavedPlace(
  id: 'ev',
  name: 'Ev',
  latitude: 41.0082,
  longitude: 28.9784,
);

/// Ebeveyn Konum sekmesini açar.
Future<(ProviderContainer, TestDevice)> _openLocation(
  WidgetTester tester, {
  List<SavedPlace> places = const [],
}) async {
  final (container, device) = await pumpApp(tester);
  await container
      .read(childRepositoryProvider)
      .updatePlaces('child_demo', places);
  await signInAsDemoParent(tester);
  await tester.tap(find.text('Konum').last);
  await tester.pumpAndSettle();
  return (container, device);
}

Future<List<SavedPlace>> _saved(ProviderContainer container) async =>
    container.read(mockDatabaseProvider).children['child_demo']!.places;

/// Listenin aşağısındaki, henüz çizilmemiş bir öğeye iner.
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isNotEmpty) return;
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find.byType(Scrollable).first,
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _scrollTo(tester, finder);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

bool _enabled(WidgetTester tester, String label) => tester
    .widget<FilledButton>(find.widgetWithText(FilledButton, label))
    .enabled;

void main() {
  group('harita ve yol tarifi', () {
    testWidgets('Konum sekmesinde çocuk haritada ve adresiyle görünür', (
      tester,
    ) async {
      await _openLocation(tester, places: [_home]);
      final map = tester.widget<AppMap>(find.byType(AppMap));
      expect(map.child!.at, (lat: 41.0082, lng: 28.9784));
      expect(map.places, [_home]);
      expect(find.text('Bağdat Cd. 12, Kadıköy'), findsOneWidget);
      expect(find.textContaining('Ev bölgesinde'), findsOneWidget);
    });

    testWidgets('Yol tarifi uygulamanın içinde açılır', (tester) async {
      final (_, device) = await _openLocation(tester);
      (device.location as FakeLocationService).moveTo(40.99, 29.03);
      await _tap(tester, find.text('Yol tarifi'));

      expect(find.text('12 dk'), findsOneWidget);
      expect(find.textContaining('4,3 km'), findsOneWidget);
      expect(find.text('Sağa dönün: Bağdat Caddesi'), findsOneWidget);
      expect(find.text('Hedefe vardınız'), findsOneWidget);
      expect(find.text('0 m'), findsNothing);
      expect(device.maps.routes.single.from, (lat: 40.99, lng: 29.03));
      expect(device.maps.routes.single.to, (lat: 41.0082, lng: 28.9784));
      final map = tester.widget<AppMap>(find.byType(AppMap));
      expect(map.route, hasLength(2));

      await _tap(tester, find.text('Yürüyerek'));
      expect(find.text('55 dk'), findsOneWidget);
      expect(device.maps.routes.last.mode, TravelMode.walk);
    });

    testWidgets('çocuk yer değiştirince yol yeniden hesaplanır', (
      tester,
    ) async {
      final (container, device) = await _openLocation(tester);
      (device.location as FakeLocationService).moveTo(40.99, 29.03);
      await _tap(tester, find.text('Yol tarifi'));
      final children = container.read(childRepositoryProvider);

      await children.updateLocation('child_demo', 41.00821, 28.97841);
      await tester.pumpAndSettle();
      expect(device.maps.routes, hasLength(1), reason: '1 metre için değil');

      await children.updateLocation('child_demo', 41.02, 28.98);
      await tester.pumpAndSettle();
      expect(device.maps.routes, hasLength(2));
      expect(device.maps.routes.last.to, (lat: 41.02, lng: 28.98));
    });

    testWidgets('ebeveynin konum izni yoksa neden ve düğme gösterilir', (
      tester,
    ) async {
      final (_, device) = await _openLocation(tester);
      final location = device.location as FakeLocationService
        ..state = LocationAccess.denied;
      await _tap(tester, find.text('Yol tarifi'));
      expect(device.maps.routes, isEmpty);
      await _tap(tester, find.text('Ayarları aç'));
      expect(location.settingsOpened, 1);
    });

    testWidgets('yol bulunamazsa söylenir ve yeniden denenebilir', (
      tester,
    ) async {
      final (_, device) = await _openLocation(tester);
      (device.location as FakeLocationService).moveTo(40.99, 29.03);
      device.maps.works = false;
      await _tap(tester, find.text('Yol tarifi'));
      expect(find.textContaining('Yol tarifi alınamadı'), findsOneWidget);
      device.maps.works = true;
      await _tap(tester, find.text('Tekrar dene'));
      expect(find.text('12 dk'), findsOneWidget);
    });

    testWidgets('yardım uyarısındaki Yol tarifi de uygulamada açılır', (
      tester,
    ) async {
      final (container, _) = await _openLocation(tester);
      await container
          .read(communicationRepositoryProvider)
          .raiseAlert('child_demo', latitude: 40.99, longitude: 29.03);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yol tarifi').last);
      await tester.pumpAndSettle();
      expect(find.text('12 dk'), findsOneWidget);

      // Geri dönünce uyarı hâlâ cevap bekler.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Gördüm, geliyorum'), findsOneWidget);
    });
  });

  group('yer kaydetme', () {
    testWidgets('çocuğun bulunduğu yer "Ev" diye kaydedilir', (tester) async {
      final (container, _) = await _openLocation(tester);
      await _tap(tester, find.text('Yer ekle'));
      expect(_enabled(tester, 'Kaydet'), isFalse, reason: 'adı yok');

      await tester.enterText(find.byType(TextField).first, 'Ev');
      await tester.pump();
      expect(_enabled(tester, 'Kaydet'), isTrue);
      await _tap(tester, find.text('Dışarıdayken uygulamayı kilitle'));
      await _tap(tester, find.text('Kaydet'));

      final place = (await _saved(container)).single;
      expect(place.name, 'Ev');
      expect(place.latitude, 41.0082);
      expect(place.radiusM, SavedPlace.defaultRadiusM);
      expect(place.notifyExit, isTrue);
      expect(place.lockOutside, isTrue);
      // Listeye dönülür ve yer görünür.
      await _scrollTo(tester, find.text('Ev'));
      expect(find.textContaining('dışarıdayken kilitli'), findsOneWidget);
    });

    testWidgets('adres aranarak veya haritaya dokunarak yer seçilir', (
      tester,
    ) async {
      final (container, _) = await _openLocation(tester);
      await _tap(tester, find.text('Yer ekle'));
      await tester.enterText(find.byType(TextField).at(1), 'moda ilkokulu');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Moda Cd. 10, Kadıköy'));
      // Adı boşsa bulunan yerin adı yazılır.
      await _tap(tester, find.text('Kaydet'));
      var place = (await _saved(container)).single;
      expect(place.name, 'Moda İlkokulu');
      expect(place.latitude, 40.98);

      await _tap(tester, find.text('Moda İlkokulu'));
      tester.widget<AppMap>(find.byType(AppMap)).onTap!((lat: 41.1, lng: 29.1));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Kaydet'));
      place = (await _saved(container)).single;
      expect((place.latitude, place.longitude), (41.1, 29.1));
    });

    testWidgets('Kaydet yalnızca değişiklik varsa açıktır', (tester) async {
      await _openLocation(tester, places: [_home]);
      await _tap(tester, find.text('Ev'));
      expect(_enabled(tester, 'Kaydet'), isFalse);
      await _tap(tester, find.text('Girince haber ver'));
      expect(_enabled(tester, 'Kaydet'), isTrue);
      await _tap(tester, find.text('Girince haber ver'));
      expect(_enabled(tester, 'Kaydet'), isFalse, reason: 'eski hâline döndü');
    });

    testWidgets('yer onay sorularak silinir', (tester) async {
      final (container, _) = await _openLocation(tester, places: [_home]);
      await _tap(tester, find.text('Ev'));
      await tester.tap(find.byTooltip('Yeri sil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(await _saved(container), hasLength(1));

      await tester.tap(find.byTooltip('Yeri sil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pumpAndSettle();
      expect(await _saved(container), isEmpty);
      expect(find.text('Yer ekle'), findsOneWidget);
    });

    testWidgets('en fazla 10 yer kaydedilir', (tester) async {
      await _openLocation(
        tester,
        places: [
          for (var i = 0; i < SavedPlace.maxCount; i++)
            _home.copyWith(id: '$i', name: 'Yer $i'),
        ],
      );
      await _scrollTo(tester, find.text('Yer 9'));
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('Yer ekle'), findsNothing);
    });
  });

  group('haber', () {
    PlaceEvent event(PlaceEventKind kind, {Duration ago = Duration.zero}) =>
        PlaceEvent(
          kind: kind,
          at: DateTime.now().subtract(ago),
          placeId: kind == PlaceEventKind.moved ? null : 'ev',
          placeName: kind == PlaceEventKind.moved ? null : 'Ev',
          distanceM: kind == PlaceEventKind.moved ? 180 : null,
        );

    Future<void> report(
      ProviderContainer container,
      WidgetTester tester,
      List<PlaceEvent> events,
    ) async {
      await container
          .read(childRepositoryProvider)
          .updateLocation('child_demo', 41, 29, placeEvents: events);
      await tester.pumpAndSettle();
    }

    testWidgets('çocuk evden çıkınca ebeveyne bildirim gider', (tester) async {
      final (container, device) = await _openLocation(tester, places: [_home]);
      final left = event(PlaceEventKind.left);
      await report(container, tester, [left]);
      expect(device.notifier.shown, ['Deniz, Ev bölgesinden çıktı']);

      // Aynı olay yeni bir konumla tekrar gelince yeniden haber verilmez.
      await report(container, tester, [left]);
      expect(device.notifier.shown, hasLength(1));
      await _scrollTo(tester, find.text('Ev bölgesinden çıktı'));
      expect(find.text('Ev bölgesinden çıktı'), findsOneWidget);
    });

    testWidgets('ekrandaki haber 10 saniye sonra kendiliğinden kapanır', (
      tester,
    ) async {
      final (container, _) = await _openLocation(tester, places: [_home]);
      await report(container, tester, [event(PlaceEventKind.left)]);
      expect(find.text('Konuma bak'), findsOneWidget);

      await tester.pump(const Duration(seconds: 11));
      await tester.pumpAndSettle();
      expect(find.text('Konuma bak'), findsNothing);
    });

    testWidgets('ebeveynin istemediği haber gönderilmez', (tester) async {
      final (container, device) = await _openLocation(
        tester,
        places: [_home.copyWith(notifyExit: false)],
      );
      await report(container, tester, [
        event(PlaceEventKind.left),
        event(PlaceEventKind.entered),
      ]);
      expect(device.notifier.shown, isEmpty);
      // Yine de geçmişte görünür.
      await _scrollTo(tester, find.text('Ev bölgesinden çıktı'));
      expect(find.text('Ev bölgesinden çıktı'), findsOneWidget);
    });

    testWidgets('hareket haberi yalnızca uygulama öndeyken susar', (
      tester,
    ) async {
      final (container, device) = await _openLocation(tester);
      await report(container, tester, [event(PlaceEventKind.moved)]);
      expect(device.notifier.shown, isEmpty);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await container
          .read(childRepositoryProvider)
          .updateLocation(
            'child_demo',
            41,
            29,
            placeEvents: [event(PlaceEventKind.moved)],
          );
      await tester.pump();
      expect(device.notifier.shown, ['Deniz hareket ediyor']);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
    });

    testWidgets('uygulama kapalıyken olanlar açılışta "Siz yokken" kartında', (
      tester,
    ) async {
      final (container, device) = await pumpApp(tester);
      await container.read(childRepositoryProvider).updatePlaces('child_demo', [
        _home,
      ]);
      await container
          .read(childRepositoryProvider)
          .updateLocation(
            'child_demo',
            41,
            29,
            placeEvents: [
              event(PlaceEventKind.left, ago: const Duration(minutes: 40)),
            ],
          );
      await signInAsDemoParent(tester);

      expect(find.text('Siz yokken'), findsOneWidget);
      expect(find.textContaining('Ev bölgesinden çıktı'), findsOneWidget);
      expect(device.notifier.shown, isEmpty, reason: 'olay eski');

      await _tap(tester, find.text('Tamam'));
      expect(find.text('Siz yokken'), findsNothing);
    });
  });
}
