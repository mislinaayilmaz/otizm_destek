import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_services.dart';
import 'test_app.dart';

/// Çocuğun kendi telefonu (kodla eşleştirilmiş).
const _ownPhone = {
  'paired_child_id': 'child_demo',
  'shared_phone': false,
  'location_setup': 'done',
};

const _lat = 40.99, _lng = 29.03;
const _home = SavedPlace(
  id: 'ev',
  name: 'Ev',
  latitude: _lat,
  longitude: _lng,
  lockOutside: true,
);

FakeLocationService _phoneAtHome() => FakeLocationService()..moveTo(_lat, _lng);

/// Çocuk modunu açar; ebeveyn önceden [places] kaydetmiştir.
Future<(ProviderContainer, FakeLocationService)> _openChild(
  WidgetTester tester, {
  List<SavedPlace> places = const [_home],
  Map<String, Object> prefs = _ownPhone,
}) async {
  final location = _phoneAtHome();
  final (container, _) = await pumpApp(
    tester,
    prefs: prefs,
    device: TestDevice(location: location),
  );
  await container
      .read(childRepositoryProvider)
      .updatePlaces('child_demo', places);
  await tester.pumpAndSettle();
  await choose(tester, 'Çocuk');
  await tester.pumpAndSettle();
  return (container, location);
}

/// Bu telefonda saklanan her şey (uygulama kapanınca kalan).
Future<Map<String, Object>> _savedPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  return {for (final key in prefs.getKeys()) key: prefs.get(key)!};
}

ChildStatus _status(ProviderContainer container) =>
    container.read(mockDatabaseProvider).statuses['child_demo']!;

void main() {
  testWidgets('evden çıkınca oyunlar kapanır, dönünce açılır', (tester) async {
    final (container, location) = await _openChild(tester);
    expect(find.text('Oyunlar'), findsOneWidget);

    location.moveTo(_lat + 0.01, _lng);
    await tester.pumpAndSettle();
    expect(find.text('Oyunlar'), findsNothing);
    expect(find.textContaining('Dönünce'), findsOneWidget);
    // Çocuk ailesine her zaman ulaşabilir.
    expect(find.text('Yardım'), findsOneWidget);
    expect(find.text('Telsiz'), findsOneWidget);
    expect(find.text('Sakinleş'), findsWidgets);
    expect(_status(container).placeEvents.single.kind, PlaceEventKind.left);

    location.moveTo(_lat, _lng);
    await tester.pumpAndSettle();
    expect(find.text('Oyunlar'), findsOneWidget);
    expect(_status(container).placeEvents.last.kind, PlaceEventKind.entered);
  });

  testWidgets('kilit istenmeyen yerden çıkınca yalnızca haber yazılır', (
    tester,
  ) async {
    final (container, location) = await _openChild(
      tester,
      places: [_home.copyWith(lockOutside: false)],
    );
    location.moveTo(_lat + 0.01, _lng);
    await tester.pumpAndSettle();
    expect(find.text('Oyunlar'), findsOneWidget);
    expect(_status(container).placeEvents, hasLength(1));
  });

  testWidgets('ebeveyn kilidi kaldırınca uygulama hemen açılır', (
    tester,
  ) async {
    final (container, location) = await _openChild(tester);
    location.moveTo(_lat + 0.01, _lng);
    await tester.pumpAndSettle();
    expect(find.text('Oyunlar'), findsNothing);

    await container.read(childRepositoryProvider).updatePlaces('child_demo', [
      _home.copyWith(lockOutside: false),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('Oyunlar'), findsOneWidget);
  });

  testWidgets('konum izni kapanırsa uygulama kilitli kalmaz', (tester) async {
    final (_, location) = await _openChild(tester);
    location.moveTo(_lat + 0.01, _lng);
    await tester.pumpAndSettle();
    expect(find.text('Oyunlar'), findsNothing);

    location.state = LocationAccess.denied;
    await tester.pump(const Duration(minutes: 5));
    await tester.pumpAndSettle();
    expect(find.text('Oyunlar'), findsOneWidget);
  });

  testWidgets('kilit uygulama yeniden açılınca da sürer', (tester) async {
    final (_, location) = await _openChild(tester);
    location.moveTo(_lat + 0.01, _lng);
    await tester.pumpAndSettle();
    final saved = await _savedPrefs();

    // Yeniden açılışta GPS henüz ölçememiş olsun.
    final (again, _) = await pumpApp(
      tester,
      prefs: {..._ownPhone, ...saved},
      device: TestDevice(location: FakeLocationService()),
    );
    await again.read(childRepositoryProvider).updatePlaces('child_demo', [
      _home,
    ]);
    await tester.pumpAndSettle();
    await choose(tester, 'Çocuk');
    await tester.pumpAndSettle();
    expect(find.text('Oyunlar'), findsNothing);
  });

  testWidgets('sık gelen ölçümler ebeveyne en çok 5 saniyede bir yazılır', (
    tester,
  ) async {
    final (container, location) = await _openChild(tester, places: const []);
    // Toplam 90 metre: hareket haberi (100 m) hemen yazılırdı.
    var writes = 0;
    final sub = container
        .read(childRepositoryProvider)
        .watchStatus('child_demo')
        .map((status) => status.latitude)
        .distinct()
        .skip(1)
        .listen((_) => writes++);
    await tester.pump(const Duration(seconds: 6));

    for (var i = 1; i <= 8; i++) {
      location.moveTo(_lat + i * 0.0001, _lng);
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(writes, 1);
    await tester.pump(const Duration(seconds: 5));
    // Son yer kaybolmaz.
    expect(writes, 2);
    expect(_status(container).latitude, closeTo(_lat + 8 * 0.0001, 1e-9));
    sub.cancel().ignore();
  });

  testWidgets('çocuğun telefonunda konum ekran kilitliyken de izlenir', (
    tester,
  ) async {
    final (_, location) = await _openChild(tester);
    expect(location.isWatched, isTrue);
    expect(location.watchedInBackground, isTrue);

    await tester.pumpWidget(const SizedBox());
    expect(location.isWatched, isFalse, reason: 'çocuk modu kapandı');
  });

  testWidgets('ortak telefonda arka planda izlenmez, el değişimi haber olmaz', (
    tester,
  ) async {
    final location = _phoneAtHome();
    final (container, _) = await pumpApp(
      tester,
      signedIn: true,
      device: TestDevice(location: location),
    );
    await container.read(childRepositoryProvider).updatePlaces('child_demo', [
      _home,
    ]);
    await choose(tester, 'Çocuk');
    await tester.pumpAndSettle();
    expect(location.watchedInBackground, isFalse);

    // Ebeveyn telefonu alıp başka yere gider, orada çocuğa yeniden verir.
    container.read(deviceModeProvider.notifier).select(DeviceMode.choosing);
    await tester.pumpAndSettle();
    location.moveTo(_lat + 0.01, _lng);
    await choose(tester, 'Çocuk');
    await tester.pumpAndSettle();
    expect(_status(container).placeEvents, isEmpty);
    expect(find.text('Oyunlar'), findsNothing, reason: 'ama kilit geçerli');
  });
}
