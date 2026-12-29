import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/logic/place_tracker.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/location_service.dart';

import 'data_providers.dart';
import 'pairing_controller.dart';

/// Çocuk modunda telefonun konumunu ebeveyne yazar ve kayıtlı yerlere giriş
/// ve çıkışı izler.
///
/// Durumu: çocuk, "dışarıdayken kilitle" denen yerlerin dışında mı?
class LocationReporter extends Notifier<bool> {
  /// Çocuk yürürken ebeveyne en sık yazma aralığı.
  static const _writeEvery = Duration(seconds: 5);

  /// Çocuk hiç hareket etmese de konum ve izin bu aralıkla yenilenir.
  static const _refreshEvery = Duration(minutes: 5);

  /// iPhone izlemeye saklı eski bir ölçümle başlayabilir; o sayılmaz.
  static const _maxFixAge = Duration(minutes: 2);

  String? _childId;
  PlaceTrack _track = const PlaceTrack();
  LocationFix? _lastFix;

  /// Ortak telefon çocuğa yeni verildi: yolda ebeveyndeydi, aradaki yer
  /// değişikliği çocuğun çıkışı değildir.
  bool _handedOver = false;

  StreamSubscription<LocationFix>? _watching;
  Timer? _refreshTimer;
  Timer? _writeTimer;
  LocationFix? _unwritten;
  ({LocationAccess access, bool? precise, bool shared})? _lastAccess;

  LocalStorage get _storage => ref.read(localStorageProvider);

  List<SavedPlace> get _places {
    final child = ref.read(currentChildProvider).value;
    return child != null && child.id == _childId ? child.places : const [];
  }

  @override
  bool build() {
    ref.onDispose(stop);
    ref.listen(currentChildProvider, (_, _) => _onPlacesChanged());
    final childId = ref.watch(pairedChildIdProvider);
    if (childId != _childId) {
      _childId = childId;
      _lastFix = null;
      _lastAccess = null;
      _track = childId == null
          ? const PlaceTrack()
          : _storage.placeTrack(childId) ?? const PlaceTrack();
    }
    return _track.isLocked(_places);
  }

  /// Çocuk modu açılınca çağrılır; [stop] ile biter.
  void start() {
    _handedOver = _storage.sharedPhone;
    _refreshTimer ??= Timer.periodic(_refreshEvery, (_) => _refresh());
    _refresh();
  }

  void stop() {
    _refreshTimer?.cancel();
    _writeTimer?.cancel();
    _watching?.cancel();
    _refreshTimer = _writeTimer = null;
    _watching = null;
  }

  Future<void> _refresh() async {
    final childId = _childId;
    if (childId == null) return;
    await sendAccess(childId);
    await sendPosition(childId);
  }

  /// Yeni bir ölçüm yapıp yazar; ölçülemezse bir şey yazmaz.
  Future<void> sendPosition(String childId) async {
    final fix = await ref.read(locationServiceProvider).current();
    if (fix == null || !ref.mounted || childId != _childId) return;
    _onFix(fix, writeNow: true);
  }

  /// Konum gelmiyorsa ebeveyn nedenini görsün. Aynı durum tekrar yazılmaz.
  Future<void> sendAccess(String childId) async {
    final location = ref.read(locationServiceProvider);
    final access = await location.access();
    final precise = await location.isPrecise();
    if (!ref.mounted || childId != _childId) return;

    if (access.granted) {
      _watch(location);
    } else {
      // Nerede olduğu bilinmeyen çocuğun uygulaması kilitli kalmasın.
      _update(_track.forgetPosition());
    }

    final now = (
      access: access,
      precise: precise,
      shared: _storage.sharedPhone,
    );
    if (now == _lastAccess) return;
    _lastAccess = now;
    ref
        .read(childRepositoryProvider)
        .reportLocationState(
          childId,
          access: access,
          precise: precise,
          sharedPhone: now.shared,
        )
        .catchError((Object e) {
          _lastAccess = null;
          debugPrint('Konum izni yazılamadı: $e');
        });
  }

  /// Yalnızca çocuk modu açıkken ve bir kez başlar.
  void _watch(LocationService location) {
    if (_watching != null || _refreshTimer == null) return;
    _watching = location
        .watch(inBackground: _storage.isChildsOwnPhone)
        .listen(
          (fix) {
            if (fix.isNewerThan(_maxFixAge)) _onFix(fix);
          },
          // İzin geri alındıysa sıradaki yenilemede yeniden denenir.
          onError: (Object e) {
            debugPrint('Konum izlenemedi: $e');
            _watching?.cancel();
            _watching = null;
          },
          onDone: () => _watching = null,
        );
  }

  void _onFix(LocationFix fix, {bool writeNow = false}) {
    if (_handedOver) {
      _handedOver = false;
      _track = _track.forgetPosition();
    }
    _lastFix = fix;
    final hasNews = _update(_track.next(fix, _places));
    _unwritten = fix;
    if (writeNow || hasNews) {
      _write(withEvents: hasNews);
    } else if (_writeTimer == null) {
      _write();
    }
  }

  void _onPlacesChanged() {
    final fix = _lastFix;
    final hasNews = _update(fix == null ? _track : _track.next(fix, _places));
    if (hasNews && fix != null) {
      _unwritten = fix;
      _write(withEvents: true);
    }
  }

  /// Yeni durumu saklar; haber verilecek yeni bir olay varsa `true` döner.
  bool _update(PlaceTrack next) {
    final before = _track.events.lastOrNull;
    _track = next;
    if (_childId case final childId?) _storage.setPlaceTrack(childId, next);
    state = next.isLocked(_places);
    return next.events.isNotEmpty && !identical(next.events.last, before);
  }

  /// Bekleyen ölçümü yazar; [_writeEvery] dolmadan gelen yeni ölçüm sürenin
  /// sonunda yazılır.
  void _write({bool withEvents = false}) {
    final fix = _unwritten;
    final childId = _childId;
    if (fix == null || childId == null) return;
    _unwritten = null;
    _writeTimer?.cancel();
    _writeTimer = _refreshTimer == null
        ? null
        : Timer(_writeEvery, () {
            _writeTimer = null;
            _write();
          });
    // İnternet yoksa yazma bağlantı gelince tamamlanır; beklenmez.
    ref
        .read(childRepositoryProvider)
        .updateLocation(
          childId,
          fix.latitude,
          fix.longitude,
          accuracyM: fix.accuracyM,
          placeEvents: withEvents ? _track.events : null,
        )
        .catchError((Object e) => debugPrint('Konum yazılamadı: $e'));
  }
}

final locationReporterProvider = NotifierProvider<LocationReporter, bool>(
  LocationReporter.new,
);
