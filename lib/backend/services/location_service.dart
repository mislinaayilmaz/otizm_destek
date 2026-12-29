import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:otizm_destek/backend/models/location_access.dart';
import 'package:otizm_destek/backend/models/location_fix.dart';

export 'package:otizm_destek/backend/models/location_fix.dart';

/// Cihazın konumunu okur ve konum iznini yönetir.
abstract class LocationService {
  /// Şu anki izin durumu; izin penceresi açmaz.
  Future<LocationAccess> access();

  /// "Kesin Konum" açık mı? İzin yoksa `null`.
  Future<bool?> isPrecise();

  /// İlk kez soruluyorsa iPhone'un "Uygulamayı kullanırken" izin penceresini açar.
  /// Daha önce cevaplandıysa pencere açılmaz; o zamanki durum döner.
  Future<LocationAccess> requestWhenInUse();

  /// "Kesin Konum" kapalıysa bu kullanım için geçici olarak kesin konum ister.
  Future<bool> requestPrecise();

  /// Uygulamanın iPhone Ayarları sayfasını açar (izin orada değiştirilir).
  Future<void> openSettings();

  /// Cihazın bildiği son konum. Yeni ölçüm yapmaz, hemen döner; yoksa `null`.
  Future<LocationFix?> lastKnown();

  /// Yeni bir ölçüm yapar ve en fazla [timeout] bekler. İzin yoksa veya
  /// konum alınamazsa `null` döner.
  Future<LocationFix?> current({
    Duration timeout = const Duration(seconds: 10),
  });

  /// Telefon yer değiştirdikçe yeni ölçümler. [inBackground]: ekran
  /// kilitliyken de sürsün (iPhone üstte mavi konum işareti gösterir).
  Stream<LocationFix> watch({required bool inBackground});
}

/// iPhone'un gerçek konumu (`geolocator`).
///
/// İzin burada istenmez: çocuk modunda izin penceresi çıkmamalı. İzin yoksa,
/// konum servisleri kapalıysa ya da ölçüm süresi dolarsa `null` döner.
class DeviceLocationService implements LocationService {
  /// Info.plist'teki `NSLocationTemporaryUsageDescriptionDictionary` anahtarı.
  static const _precisePurpose = 'CocukGuvenligi';

  static LocationAccess _access(LocationPermission permission) =>
      switch (permission) {
        // iOS'ta "henüz sorulmadı" da `denied` olarak gelir; kalıcı ret `deniedForever`.
        LocationPermission.denied ||
        LocationPermission.unableToDetermine => LocationAccess.notAsked,
        LocationPermission.deniedForever => LocationAccess.denied,
        LocationPermission.whileInUse => LocationAccess.whileInUse,
        LocationPermission.always => LocationAccess.always,
      };

  @override
  Future<LocationAccess> access() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationAccess.servicesOff;
      }
      return _access(await Geolocator.checkPermission());
    } on Exception {
      return LocationAccess.notAsked;
    }
  }

  @override
  Future<bool?> isPrecise() async {
    try {
      if (!(await access()).granted) return null;
      return await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.precise;
    } on Exception {
      return null;
    }
  }

  @override
  Future<LocationAccess> requestWhenInUse() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationAccess.servicesOff;
      }
      return _access(await Geolocator.requestPermission());
    } on Exception {
      return access();
    }
  }

  @override
  Future<bool> requestPrecise() async {
    try {
      final status = await Geolocator.requestTemporaryFullAccuracy(
        purposeKey: _precisePurpose,
      );
      return status == LocationAccuracyStatus.precise;
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();

  Future<bool> _allowed() async => (await access()).granted;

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

  @override
  Stream<LocationFix> watch({required bool inBackground}) =>
      Geolocator.getPositionStream(
        locationSettings: AppleSettings(
          // iOS'ta yaklaşık 10 metre kesinlik; "best"e göre pili az harcar.
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
          pauseLocationUpdatesAutomatically: false,
          allowBackgroundLocationUpdates: inBackground,
          showBackgroundLocationIndicator: inBackground,
        ),
      ).map(_fix);
}

/// Demo modunda da gerçek konum kullanılır; testler sahteyle değiştirir.
final locationServiceProvider = Provider<LocationService>(
  (ref) => DeviceLocationService(),
);
