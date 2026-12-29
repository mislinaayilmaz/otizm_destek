import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/location_service.dart';

/// Çocuğun telefonunun konumunu ve konum iznini ebeveyne yazar.
class LocationReporter {
  LocationReporter(this._ref);

  final Ref _ref;
  ({LocationAccess access, bool? precise, bool shared})? _lastWritten;

  /// Yeni bir ölçüm yapıp yazar; ölçülemezse bir şey yazmaz.
  Future<void> sendPosition(String childId) async {
    final children = _ref.read(childRepositoryProvider);
    final fix = await _ref.read(locationServiceProvider).current();
    if (fix == null) return;
    await children.updateLocation(
      childId,
      fix.latitude,
      fix.longitude,
      accuracyM: fix.accuracyM,
    );
  }

  /// Konum gelmiyorsa ebeveyn nedenini görsün. Aynı durum tekrar yazılmaz.
  Future<void> sendAccess(String childId) async {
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

final locationReporterProvider = Provider<LocationReporter>(
  LocationReporter.new,
);
