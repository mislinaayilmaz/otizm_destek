import 'dart:math';

/// Haritada bir nokta.
typedef GeoPoint = ({double lat, double lng});

/// Harita hesapları.
abstract final class Geo {
  static const _earthRadiusM = 6371000.0;

  /// İki nokta arası kuş uçuşu mesafe (metre).
  static double distanceM(double lat1, double lng1, double lat2, double lng2) {
    final dLat = _radians(lat2 - lat1);
    final dLng = _radians(lng2 - lng1);
    final a =
        pow(sin(dLat / 2), 2) +
        cos(_radians(lat1)) * cos(_radians(lat2)) * pow(sin(dLng / 2), 2);
    return 2 * _earthRadiusM * asin(min(1, sqrt(a)));
  }

  /// [center] çevresindeki dairenin sığdığı karenin iki köşesi.
  static List<GeoPoint> corners(GeoPoint center, num radiusM) {
    final dLat = radiusM / _earthRadiusM * 180 / pi;
    final dLng = dLat / cos(_radians(center.lat));
    return [
      (lat: center.lat - dLat, lng: center.lng - dLng),
      (lat: center.lat + dLat, lng: center.lng + dLng),
    ];
  }

  static double _radians(double degrees) => degrees * pi / 180;
}
