import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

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

/// iPhone'un gerçek konumu (`geolocator`).
///
/// İzin burada istenmez: çocuk modunda izin penceresi çıkmamalı. İzin yoksa,
/// konum servisleri kapalıysa ya da ölçüm süresi dolarsa `null` döner.
class DeviceLocationService implements LocationService {
  Future<bool> _allowed() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;
    final permission = await Geolocator.checkPermission();
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  static LocationFix _fix(Position p) => LocationFix(
    latitude: p.latitude,
    longitude: p.longitude,
    at: p.timestamp,
    accuracyM: p.accuracy,
  );

  @override
  Future<LocationFix?> lastKnown() async {
    try {
      if (!await _allowed()) return null;
      final position = await Geolocator.getLastKnownPosition();
      return position == null ? null : _fix(position);
    } on Exception {
      return null;
    }
  }

  @override
  Future<LocationFix?> current({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    try {
      if (!await _allowed()) return null;
      final position = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.best,
          timeLimit: timeout,
        ),
      );
      return _fix(position);
    } on Exception {
      // Süre doldu (TimeoutException), izin geri alındı veya servis kapandı.
      return null;
    }
  }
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

/// Demo modunda da gerçek konum kullanılır; testler sahteyle değiştirir.
final locationServiceProvider = Provider<LocationService>(
  (ref) => DeviceLocationService(),
);
