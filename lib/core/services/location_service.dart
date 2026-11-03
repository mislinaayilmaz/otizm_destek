import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;
}

/// Cihazın konumunu okur.
abstract class LocationService {
  /// İzin yoksa veya konum alınamazsa `null` döner.
  Future<GeoPoint?> currentPosition();
}

/// Geliştirme için sahte konum: İstanbul civarında küçük oynamalar.
///
/// TODO(konum): `geolocator` paketiyle gerçek konum + arka plan servisi.
class MockLocationService implements LocationService {
  final _random = Random();

  @override
  Future<GeoPoint?> currentPosition() async {
    double jitter() => (_random.nextDouble() - 0.5) / 500;
    return GeoPoint(41.0082 + jitter(), 28.9784 + jitter());
  }
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => MockLocationService(),
);
