import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bir konum ölçümü.
class LocationFix {
  const LocationFix({
    required this.latitude,
    required this.longitude,
    required this.at,
    this.accuracyM,
  });

  final double latitude;
  final double longitude;

  /// Ölçümün yapıldığı an.
  final DateTime at;

  /// Ölçümün kesinliği (metre); bilinmiyorsa `null`.
  final double? accuracyM;

  /// Ölçüm en fazla [maxAge] kadar eski mi?
  bool isNewerThan(Duration maxAge, {DateTime? now}) =>
      (now ?? DateTime.now()).difference(at) <= maxAge;
}

/// Cihazın konumunu okur.
abstract class LocationService {
  /// Cihazın bildiği son konum. Yeni ölçüm yapmaz, hemen döner; yoksa `null`.
  Future<LocationFix?> lastKnown();

  /// Yeni bir ölçüm yapar ve en fazla [timeout] bekler. İzin yoksa veya
  /// konum alınamazsa `null` döner.
  Future<LocationFix?> current({
    Duration timeout = const Duration(seconds: 10),
  });
}

/// Geliştirme için sahte konum: İstanbul civarında küçük oynamalar.
///
/// TODO(konum): `geolocator` paketiyle gerçek konum + arka plan servisi.
class MockLocationService implements LocationService {
  final _random = Random();
  LocationFix? _last;

  LocationFix _measure() {
    double jitter() => (_random.nextDouble() - 0.5) / 500;
    return _last = LocationFix(
      latitude: 41.0082 + jitter(),
      longitude: 28.9784 + jitter(),
      at: DateTime.now(),
      accuracyM: 10,
    );
  }

  @override
  Future<LocationFix?> lastKnown() async => _last ?? _measure();

  @override
  Future<LocationFix?> current({
    Duration timeout = const Duration(seconds: 10),
  }) async => _measure();
}

/// Testlerde kullanılan, ne döneceği ve ne kadar bekleyeceği ayarlanabilen sahte.
class FakeLocationService implements LocationService {
  FakeLocationService({this.last, this.fresh, this.delay = Duration.zero});

  /// [lastKnown]'un döneceği konum.
  LocationFix? last;

  /// [current]'ın döneceği konum.
  LocationFix? fresh;

  /// [current]'ın ölçüm süresi (gerçek GPS birkaç saniye sürebilir).
  Duration delay;

  int currentCalls = 0;

  @override
  Future<LocationFix?> lastKnown() async => last;

  @override
  Future<LocationFix?> current({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    currentCalls++;
    if (delay > timeout) {
      await Future<void>.delayed(timeout);
      return null;
    }
    await Future<void>.delayed(delay);
    if (fresh != null) last = fresh;
    return fresh;
  }
}

final locationServiceProvider = Provider<LocationService>(
  (ref) => MockLocationService(),
);
