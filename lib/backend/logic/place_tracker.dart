import 'dart:math';

import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/models/location_fix.dart';
import 'package:otizm_destek/backend/models/place_event.dart';
import 'package:otizm_destek/backend/models/saved_place.dart';
import 'package:otizm_destek/backend/utils/read_map.dart';

/// Çocuğun kayıtlı yerlere göre durumu: hangisinin içinde, neler oldu?
///
/// Arayüzden ve telefondan bağımsızdır: her ölçümde [next] yeni durumu verir.
class PlaceTrack {
  const PlaceTrack({
    this.inside = const {},
    this.events = const [],
    this.anchor,
  });

  /// Bundan kaba ölçümler hiç sayılmaz (ör. "Kesin Konum" kapalı).
  static const _maxAccuracyM = 200.0;

  /// Sınırda gidip gelen ölçüm "çıktı" saydırmasın diye bırakılan pay.
  static const _exitMarginM = 30.0;

  static const _movedM = 100;
  static const _movedEvery = Duration(minutes: 10);
  static const _maxEvents = 20;

  /// [SavedPlace.areaKey] → içeride mi? Kaydı olmayan yer henüz bilinmiyor.
  final Map<String, bool> inside;

  /// Eskiden yeniye son olaylar.
  final List<PlaceEvent> events;

  /// Hareketin ölçüldüğü başlangıç noktası (son haber verilen yer).
  final ({double lat, double lng, DateTime at})? anchor;

  /// Yeni bir ölçümden sonraki durum. İlk kez görülen yer için haber yazılmaz.
  PlaceTrack next(LocationFix fix, List<SavedPlace> places) {
    final accuracy = fix.accuracyM ?? 0;
    if (accuracy > _maxAccuracyM) return this;

    final now = <String, bool>{};
    final news = <PlaceEvent>[];
    for (final place in places) {
      final before = inside[place.areaKey];
      final distance = place.distanceTo(fix.latitude, fix.longitude);
      final uncertain =
          distance > place.radiusM &&
          distance <= place.radiusM + max(accuracy, _exitMarginM);
      // Sınıra yakın ölçümde önceki bilgi geçerlidir; önceki bilgi de yoksa
      // yer bilinmiyor kalır.
      if (uncertain && before == null) continue;
      final isIn = uncertain ? before! : distance <= place.radiusM;
      now[place.areaKey] = isIn;
      if (before != null && before != isIn) {
        news.add(
          PlaceEvent(
            kind: isIn ? PlaceEventKind.entered : PlaceEventKind.left,
            at: fix.at,
            placeId: place.id,
            placeName: place.name,
          ),
        );
      }
    }

    final here = (lat: fix.latitude, lng: fix.longitude, at: fix.at);
    final from = anchor;
    var nextAnchor = from ?? here;
    if (news.isNotEmpty || now.containsValue(true)) {
      // Yerin içinde hareket haberi verilmez; çıkınca ölçüm buradan başlar.
      nextAnchor = here;
    } else if (from != null) {
      final moved = Geo.distanceM(from.lat, from.lng, here.lat, here.lng);
      final lastMove = events
          .where((e) => e.kind == PlaceEventKind.moved)
          .lastOrNull;
      final quiet =
          lastMove != null && fix.at.difference(lastMove.at) < _movedEvery;
      if (moved > _movedM && !quiet) {
        news.add(
          PlaceEvent(
            kind: PlaceEventKind.moved,
            at: fix.at,
            distanceM: moved.round(),
          ),
        );
        nextAnchor = here;
      }
    }

    final all = [...events, ...news];
    return PlaceTrack(
      inside: now,
      events: all.sublist(max(0, all.length - _maxEvents)),
      anchor: nextAnchor,
    );
  }

  /// Çocuk, ebeveynin "dışarıdayken kilitle" dediği yerlerin hepsinin dışında
  /// mı? Biri bile bilinmiyorsa kilitlenmez.
  bool isLocked(List<SavedPlace> places) {
    final locking = places.where((place) => place.lockOutside);
    return locking.isNotEmpty &&
        locking.every((place) => inside[place.areaKey] == false);
  }

  /// Konum artık bilinmiyor (izin kapandı, telefon el değiştirdi): sonraki
  /// ölçüm yeni bir başlangıçtır.
  PlaceTrack forgetPosition() => PlaceTrack(events: events);

  Map<String, dynamic> toMap() => {
    'inside': inside,
    'events': [for (final event in events) event.toMap()],
    if (anchor case final a?)
      'anchor': {'lat': a.lat, 'lng': a.lng, 'at': a.at.millisecondsSinceEpoch},
  };

  factory PlaceTrack.fromMap(Map<String, dynamic> map) {
    final anchor = map.readMap('anchor');
    final lat = anchor?.readDouble('lat');
    final lng = anchor?.readDouble('lng');
    final at = anchor?.readTime('at');
    return PlaceTrack(
      inside: {
        for (final MapEntry(:key, :value)
            in (map.readMap('inside') ?? const {}).entries)
          if (value is bool) key: value,
      },
      events: [
        for (final event in map.readMaps('events'))
          ?PlaceEvent.tryFromMap(event),
      ],
      anchor: lat == null || lng == null || at == null
          ? null
          : (lat: lat, lng: lng, at: at),
    );
  }
}
