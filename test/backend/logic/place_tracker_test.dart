import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/logic/place_tracker.dart';
import 'package:otizm_destek/backend/models/models.dart';

/// Kadıköy; enlemde 0.001 derece yaklaşık 111 metredir.
const _lat = 40.99, _lng = 29.03;
const _home = SavedPlace(
  id: 'ev',
  name: 'Ev',
  latitude: _lat,
  longitude: _lng,
  radiusM: 150,
);
final _noon = DateTime(2026, 12, 29, 12);

/// Evin [meters] metre kuzeyinde bir ölçüm.
LocationFix _at(double meters, {double accuracy = 10, int minute = 0}) =>
    LocationFix(
      latitude: _lat + meters / 111195,
      longitude: _lng,
      at: _noon.add(Duration(minutes: minute)),
      accuracyM: accuracy,
    );

void main() {
  test('iki nokta arası mesafe metre olarak doğru', () {
    expect(
      Geo.distanceM(41.0082, 28.9784, 40.99, 29.03),
      closeTo(4783, 30), // Sultanahmet → Kadıköy
    );
    expect(Geo.distanceM(_lat, _lng, _lat, _lng), 0);
  });

  group('giriş ve çıkış', () {
    test('evden çıkınca bir kez "çıktı", dönünce bir kez "girdi" yazılır', () {
      var track = const PlaceTrack().next(_at(0), [_home]);
      expect(track.events, isEmpty, reason: 'ilk ölçüm haber değildir');

      track = track.next(_at(400, minute: 5), [_home]);
      expect(track.events.single.kind, PlaceEventKind.left);
      expect(track.events.single.placeName, 'Ev');
      expect(track.events.single.at, _noon.add(const Duration(minutes: 5)));

      track = track.next(_at(450, minute: 6), [_home]);
      expect(track.events, hasLength(1));

      track = track.next(_at(20, minute: 20), [_home]);
      expect(track.events.last.kind, PlaceEventKind.entered);
      expect(track.events, hasLength(2));
    });

    test('sınırda gidip gelen ölçüm haber üretmez', () {
      var track = const PlaceTrack().next(_at(100), [_home]);
      for (final meters in [160.0, 140.0, 175.0, 120.0]) {
        track = track.next(_at(meters), [_home]);
      }
      expect(track.events, isEmpty);
    });

    test('kaba ölçüm çıkış saydırmaz, çok kaba ölçüm hiç sayılmaz', () {
      final start = const PlaceTrack().next(_at(0), [_home]);
      expect(start.next(_at(300, accuracy: 180), [_home]).events, isEmpty);
      expect(start.next(_at(9000, accuracy: 3000), [_home]).events, isEmpty);
    });

    test(
      'yeni eklenen veya yeri değişen bölge kendiliğinden haber üretmez',
      () {
        var track = const PlaceTrack().next(_at(0), [_home]);
        final moved = _home.copyWith(latitude: _lat + 0.05);
        track = track.next(_at(1), [moved]);
        expect(track.events, isEmpty);
      },
    );

    test('yalnızca son 20 olay tutulur', () {
      var track = const PlaceTrack().next(_at(0), [_home]);
      for (var i = 0; i < 15; i++) {
        track = track.next(_at(400, minute: i * 2), [_home]);
        track = track.next(_at(0, minute: i * 2 + 1), [_home]);
      }
      expect(track.events, hasLength(20));
      expect(track.events.last.kind, PlaceEventKind.entered);
    });
  });

  group('hareket haberi', () {
    test('bölge dışında 100 metreden fazla yürüyünce haber yazılır', () {
      var track = const PlaceTrack().next(_at(1000), [_home]);
      track = track.next(_at(1060, minute: 11), [_home]);
      expect(track.events, isEmpty);
      track = track.next(_at(1130, minute: 12), [_home]);
      expect(track.events.single.kind, PlaceEventKind.moved);
      expect(track.events.single.distanceM, closeTo(130, 2));
    });

    test('en fazla 10 dakikada bir yazılır', () {
      var track = const PlaceTrack().next(_at(1000), [_home]);
      track = track.next(_at(1200, minute: 1), [_home]);
      track = track.next(_at(1400, minute: 5), [_home]);
      expect(track.events, hasLength(1));
      track = track.next(_at(1600, minute: 12), [_home]);
      expect(track.events, hasLength(2));
      expect(track.events.last.distanceM, closeTo(400, 2));
    });

    test('kayıtlı yerin içindeyken yazılmaz', () {
      final park = _home.copyWith(radiusM: 1000);
      var track = const PlaceTrack().next(_at(0), [park]);
      track = track.next(_at(500, minute: 20), [park]);
      expect(track.events, isEmpty);
    });

    test('bölgeden çıkış haberine ayrıca hareket haberi eklenmez', () {
      var track = const PlaceTrack().next(_at(0), [_home]);
      track = track.next(_at(400, minute: 20), [_home]);
      expect(track.events.single.kind, PlaceEventKind.left);
    });
  });

  group('dışarıdayken kilit', () {
    final locking = _home.copyWith(lockOutside: true);
    final school = locking.copyWith(id: 'okul', latitude: _lat + 0.05);

    test('kilit isteyen yerin dışında kilitlenir, dönünce açılır', () {
      var track = const PlaceTrack().next(_at(0), [locking]);
      expect(track.isLocked([locking]), isFalse);
      track = track.next(_at(400), [locking]);
      expect(track.isLocked([locking]), isTrue);
      track = track.next(_at(0), [locking]);
      expect(track.isLocked([locking]), isFalse);
    });

    test('kilit istemeyen yer hiç kilitlemez', () {
      final track = const PlaceTrack().next(_at(400), [_home]);
      expect(track.isLocked([_home]), isFalse);
    });

    test('kilitli yerlerden birinin içindeyse açık kalır', () {
      final track = const PlaceTrack().next(_at(0), [locking, school]);
      expect(track.isLocked([locking, school]), isFalse);
      final outside = track.next(_at(2000), [locking, school]);
      expect(outside.isLocked([locking, school]), isTrue);
    });

    test('konum bilinmiyorsa kilitlenmez', () {
      expect(const PlaceTrack().isLocked([locking]), isFalse);
      final out = const PlaceTrack().next(_at(400), [locking]);
      expect(out.forgetPosition().isLocked([locking]), isFalse);
      final again = out.forgetPosition().next(_at(5000), [locking]);
      expect(again.events, isEmpty, reason: 'ölçüm baştan başlar');
    });

    test('ilk ölçüm sınırda ve belirsizse kilitlenmez', () {
      final edge = const PlaceTrack().next(_at(250, accuracy: 150), [locking]);
      expect(edge.isLocked([locking]), isFalse);
      expect(edge.next(_at(400), [locking]).isLocked([locking]), isTrue);
    });
  });

  test('durum telefona yazılıp geri okunur; bozuk kayıt boş sayılır', () {
    final locking = _home.copyWith(lockOutside: true);
    var track = const PlaceTrack().next(_at(0), [locking]);
    track = track.next(_at(400, minute: 5), [locking]);
    final read = PlaceTrack.fromMap(track.toMap());
    expect(read.isLocked([locking]), isTrue);
    expect(read.events.single.kind, PlaceEventKind.left);
    expect(read.next(_at(410), [locking]).events, hasLength(1));
    expect(PlaceTrack.fromMap({'inside': 3, 'events': 'x'}).events, isEmpty);
  });
}
