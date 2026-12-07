import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/location_service.dart';

/// Çocuk cihazında "Konum paylaşımı" kurulum ekranı gösterilmeli mi?
///
/// Ayrı çocuk cihazında, kurulum tamamlanana kadar `true`. Aynı telefon
/// modunda kurulum yoktur: izin, ebeveyn çocuk moduna geçerken istenir.
/// "Şimdi değil" yalnızca bu açılış için geçer; uygulama yeniden açılınca
/// ekran tekrar gelir.
class LocationSetupController extends Notifier<bool> {
  @override
  bool build() {
    final storage = ref.watch(localStorageProvider);
    return !storage.sharedPhone && !storage.locationSetupDone;
  }

  Future<void> complete() async {
    await ref.read(localStorageProvider).setLocationSetupDone(true);
    state = false;
  }

  void skipForNow() => state = false;

  /// Yeni eşleşmede kurulum yeniden başlar.
  Future<void> restart() async {
    await ref.read(localStorageProvider).setLocationSetupDone(false);
    ref.invalidateSelf();
  }
}

final locationSetupNeededProvider =
    NotifierProvider<LocationSetupController, bool>(
      LocationSetupController.new,
    );

/// Konum izni durumunu ebeveyne bildirir; aynı durum tekrar yazılmaz.
class LocationStateReporter {
  LocationStateReporter(this._ref);

  final Ref _ref;
  ({LocationAccess access, bool? precise, bool shared})? _lastWritten;

  Future<void> report(String childId) async {
    final location = _ref.read(locationServiceProvider);
    final children = _ref.read(childRepositoryProvider);
    final shared = _ref.read(localStorageProvider).sharedPhone;
    final access = await location.access();
    final precise = await location.isPrecise();
    final now = (access: access, precise: precise, shared: shared);
    if (now == _lastWritten) return;
    await children.reportLocationState(
      childId,
      access: access,
      precise: precise,
      sharedPhone: shared,
    );
    _lastWritten = now;
  }
}

final locationStateReporterProvider = Provider<LocationStateReporter>(
  LocationStateReporter.new,
);
