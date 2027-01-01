// Telefonun donanımına bağlı servislerin testlerdeki sahteleri.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/mock/mock_auth_repository.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/services/biometric_service.dart';
import 'package:otizm_destek/backend/services/listening_service.dart';
import 'package:otizm_destek/backend/services/location_service.dart';
import 'package:otizm_destek/backend/services/map_service.dart';
import 'package:otizm_destek/backend/services/notification_service.dart';
import 'package:otizm_destek/backend/services/phone_call_service.dart';
import 'package:otizm_destek/backend/services/secret_store.dart';
import 'package:otizm_destek/backend/services/voice_audio_service.dart';

import 'texts.dart';

/// Testler için ayarlanabilir sahte doğrulama.
class FakeBiometricAuth implements BiometricAuth {
  FakeBiometricAuth({this.available = true, this.succeeds = true});

  bool available;
  bool succeeds;
  int attempts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    attempts++;
    return available && succeeds;
  }
}

/// Konuşma tanıma olmayan ortamlar (testler) için.
class UnavailableListeningService implements ListeningService {
  @override
  Future<bool> isAllowed() async => false;

  @override
  Future<bool> initialize() async => false;

  @override
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required void Function() onDone,
    void Function(double level)? onLevel,
    Duration? patience,
  }) async => onDone();

  @override
  Future<void> stop() async {}
}

/// Çocuğun ne zaman ne söyleyeceği testten ayarlanır.
class FakeListeningService implements ListeningService {
  FakeListeningService({this.allowed = true});

  /// Mikrofon izni önceden verilmiş mi?
  bool allowed;

  /// İzin penceresi kaç kez açıldı?
  int asked = 0;

  void Function(String words, bool isFinal)? _onResult;
  void Function()? _onDone;

  bool get isListening => _onDone != null;

  /// Çocuk konuşur ve susar.
  void say(String words) {
    final done = _onDone;
    _onDone = null;
    _onResult?.call(words, true);
    done?.call();
  }

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> initialize() async {
    if (!allowed) asked++;
    return allowed = true;
  }

  @override
  Future<void> listen({
    required void Function(String words, bool isFinal) onResult,
    required void Function() onDone,
    void Function(double level)? onLevel,
    Duration? patience,
  }) async {
    _onResult = onResult;
    _onDone = onDone;
  }

  @override
  Future<void> stop() async => _onDone = null;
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

  final _moves = StreamController<LocationFix>.broadcast();

  /// Konum şu an sürekli izleniyor mu; ekran kilitliyken de istendi mi?
  bool get isWatched => _moves.hasListener;
  bool? watchedInBackground;

  @override
  Stream<LocationFix> watch({required bool inBackground}) {
    watchedInBackground = inBackground;
    return _moves.stream;
  }

  /// Telefon başka bir yere taşınır.
  void moveTo(double latitude, double longitude, {double accuracyM = 10}) {
    fresh = last = LocationFix(
      latitude: latitude,
      longitude: longitude,
      at: DateTime.now(),
      accuracyM: accuracyM,
    );
    _moves.add(fresh!);
  }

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

/// Testler için: hep aynı yolu, adresi ve arama sonucunu verir.
class FakeMapService implements MapService {
  final routes = <({GeoPoint from, GeoPoint to, TravelMode mode})>[];

  /// `false`: internet yok veya yol bulunamadı.
  bool works = true;

  List<FoundPlace> found = const [
    FoundPlace(
      name: 'Moda İlkokulu',
      address: 'Moda Cd. 10, Kadıköy',
      at: (lat: 40.98, lng: 29.02),
    ),
  ];

  @override
  Future<MapRoute?> route({
    required GeoPoint from,
    required GeoPoint to,
    required TravelMode mode,
  }) async {
    routes.add((from: from, to: to, mode: mode));
    if (!works) return null;
    return MapRoute(
      distanceM: 4300,
      duration: Duration(minutes: mode == TravelMode.walk ? 55 : 12),
      steps: const [
        RouteStep('Sağa dönün: Bağdat Caddesi', 300),
        RouteStep('Hedefe vardınız', 0),
      ],
      points: [from, to],
    );
  }

  @override
  Future<String?> addressOf(GeoPoint at, {required String language}) async =>
      !works
      ? null
      : language == 'tr'
      ? 'Bağdat Cd. 12, Kadıköy'
      : '12 Baker Street, London';

  @override
  Future<List<FoundPlace>> search(String query, {GeoPoint? near}) async =>
      works ? found : const [];
}

/// Testler için: gösterilen bildirimleri biriktirir.
class FakeAlertNotifier implements AlertNotifier {
  final shown = <String>[];

  /// Bildirim izni şu an var mı; sorulursa ebeveyn kabul eder mi?
  bool allowed = true;
  bool willAllow = true;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    requests++;
    return allowed = allowed || willAllow;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  Future<void> notify({
    required int id,
    required String title,
    required String body,
    bool urgent = false,
  }) async {
    shown.add(title);
    debugPrint('[Bildirim] $title — $body');
  }
}

/// Testler için: aranan numaraları biriktirir.
class FakePhoneCaller implements PhoneCaller {
  final called = <String>[];
  bool succeeds = true;

  @override
  Future<bool> call(String number) async {
    if (succeeds) called.add(number);
    return succeeds;
  }
}

/// Testler için: bellekte tutar.
class FakeSecretStore implements SecretStore {
  FakeSecretStore([Map<String, String>? values]) : values = {...?values};

  final Map<String, String> values;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String? value) async =>
      value == null ? values.remove(key) : values[key] = value;
}

/// Testler için: kayıt ve çalma yapılmış gibi davranır.
class FakeVoiceRecorder implements VoiceRecorder {
  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<void> start() async {}

  @override
  Future<RecordedClip?> stop() async =>
      RecordedClip(Uint8List.fromList(const [1, 2, 3]), 1500);

  @override
  Future<void> cancel() async {}
}

class FakeVoicePlayer implements VoicePlayer {
  final _complete = StreamController<void>.broadcast();
  int plays = 0;

  @override
  Future<void> play(Uint8List audio) async {
    plays++;
    _complete.add(null);
  }

  @override
  Future<void> stop() async {}

  @override
  Stream<void> get onComplete => _complete.stream;
}

/// Firebase gibi: şifre, e-postadaki bağlantının açtığı sayfada değişir.
class FakeEmailLinkAuth extends MockAuthRepository {
  FakeEmailLinkAuth(MockDatabase db) : super(db, () => turkish);

  final asked = <String>[];

  @override
  Future<CodeChallenge> requestPasswordReset(
    CodeChannel channel,
    String destination,
  ) async {
    asked.add(destination);
    return CodeChallenge(
      id: destination,
      channel: channel,
      delivery: CodeDelivery.emailLink,
      maskedDestination: 'd••o@otizm.app',
      resendAvailableAt: DateTime.now().add(const Duration(minutes: 1)),
    );
  }
}
