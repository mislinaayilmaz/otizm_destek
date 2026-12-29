import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/models/map_route.dart';
import 'package:otizm_destek/backend/utils/read_map.dart';

/// Yol tarifi, adres ve yer arama.
abstract class MapService {
  /// Yol bulunamazsa veya internet yoksa `null`.
  Future<MapRoute?> route({
    required GeoPoint from,
    required GeoPoint to,
    required TravelMode mode,
  });

  /// "Bağdat Cd. 12, Kadıköy" gibi; bulunamazsa `null`.
  Future<String?> addressOf(GeoPoint at, {required String language});

  /// Adrese veya ada göre arar; [near] yakınındakiler öne çıkar.
  Future<List<FoundPlace>> search(String query, {GeoPoint? near});
}

/// Apple Haritalar (MapKit); ücretsizdir, anahtar istemez.
/// Yerel tarafı: `ios/Runner/NativeMap.swift`.
class AppleMapService implements MapService {
  static const _channel = MethodChannel('otizm/map_service');
  static const _patience = Duration(seconds: 15);

  static Map<String, double> _map(GeoPoint p) => {'lat': p.lat, 'lng': p.lng};

  Future<T?> _call<T>(String method, Map<String, Object?> args) async {
    try {
      return await _channel.invokeMethod<T>(method, args).timeout(_patience);
    } on Exception catch (e) {
      debugPrint('Harita ($method): $e');
      return null;
    }
  }

  @override
  Future<MapRoute?> route({
    required GeoPoint from,
    required GeoPoint to,
    required TravelMode mode,
  }) async {
    final answer = await _call<Map<dynamic, dynamic>>('route', {
      'from': _map(from),
      'to': _map(to),
      'walk': mode == TravelMode.walk,
    });
    if (answer == null) return null;
    final map = Map<String, dynamic>.from(answer);
    final flat = map.read<List<dynamic>>('points') ?? const [];
    return MapRoute(
      distanceM: map.readDouble('distanceM') ?? 0,
      duration: Duration(seconds: (map.readDouble('durationS') ?? 0).round()),
      steps: [
        for (final step in map.readMaps('steps'))
          RouteStep(
            step.read<String>('text') ?? '',
            step.readDouble('distanceM') ?? 0,
          ),
      ],
      points: [
        for (var i = 0; i + 1 < flat.length; i += 2)
          (lat: flat[i] as double, lng: flat[i + 1] as double),
      ],
    );
  }

  @override
  Future<String?> addressOf(GeoPoint at, {required String language}) =>
      _call<String>('address', {'at': _map(at), 'language': language});

  @override
  Future<List<FoundPlace>> search(String query, {GeoPoint? near}) async {
    final answer = await _call<List<dynamic>>('search', {
      'query': query,
      'near': near == null ? null : _map(near),
    });
    return [
      for (final item in {'items': answer}.readMaps('items'))
        FoundPlace(
          name: item.read<String>('name') ?? '',
          address: item.read<String>('address') ?? '',
          at: (
            lat: item.readDouble('latitude') ?? 0,
            lng: item.readDouble('longitude') ?? 0,
          ),
        ),
    ];
  }
}

final mapServiceProvider = Provider<MapService>((ref) => AppleMapService());
