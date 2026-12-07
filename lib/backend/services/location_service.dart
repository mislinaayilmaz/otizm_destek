import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'package:otizm_destek/backend/models/location_access.dart';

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
}

/// Testlerde kullanılan, ne döneceği ve ne kadar bekleyeceği ayarlanabilen sahte.
class FakeLocationService implements LocationService {
  FakeLocationService({
    this.last,
    this.fresh,
    this.delay = Duration.zero,
    this.state = LocationAccess.whileInUse,
    this.precise = true,
    this.answer = LocationAccess.whileInUse,
    this.preciseAnswer = true,
  });

  /// Şu anki izin durumu.
  LocationAccess state;

  /// "Kesin Konum" açık mı?
  bool precise;

  /// İzin penceresi açılırsa kullanıcının vereceği cevap.
  LocationAccess answer;

  /// Geçici kesin konum istenirse verilecek cevap.
  bool preciseAnswer;

  int whenInUseRequests = 0;
  int preciseRequests = 0;
  int settingsOpened = 0;

  @override
  Future<LocationAccess> access() async => state;

  @override
  Future<bool?> isPrecise() async => state.granted ? precise : null;

  @override
  Future<LocationAccess> requestWhenInUse() async {
    whenInUseRequests++;
    // iPhone gibi: pencere yalnızca ilk kez açılır.
    if (state == LocationAccess.notAsked) state = answer;
    return state;
  }

  @override
  Future<bool> requestPrecise() async {
    preciseRequests++;
    precise = preciseAnswer;
    return precise;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;

  /// [lastKnown]'un döneceği konum.
  LocationFix? last;

  /// [current]'ın döneceği konum.
  LocationFix? fresh;

  /// [current]'ın ölçüm süresi (gerçek GPS birkaç saniye sürebilir).
  Duration delay;

  int currentCalls = 0;

  @override
  Future<LocationFix?> lastKnown() async => state.granted ? last : null;

  @override
  Future<LocationFix?> current({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    currentCalls++;
    if (!state.granted) return null;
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
