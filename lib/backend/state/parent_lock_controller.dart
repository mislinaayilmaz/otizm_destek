import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/models/location_access.dart';
import 'package:otizm_destek/backend/services/location_service.dart';

import 'device_mode_controller.dart';
import 'pairing_controller.dart';

/// Ebeveyn alanının bu oturumda açılıp açılmadığı.
///
/// Uygulama her açıldığında kilitli başlar. Şifreyle giriş yapılsa bile
/// ebeveyn alanına girmek için ayrıca Face ID (veya PIN) gerekir.
class ParentLockController extends Notifier<bool> {
  @override
  bool build() => false;

  void unlock() => state = true;
  void lock() => state = false;
}

final parentUnlockedProvider = NotifierProvider<ParentLockController, bool>(
  ParentLockController.new,
);

/// Aynı telefonda ebeveyn ↔ çocuk modu geçişleri.
class ModeSwitcher {
  ModeSwitcher(this._ref);

  final Ref _ref;

  /// Ebeveyn telefonu, seçilen çocuk için çocuk moduna geçer.
  /// Ebeveyn alanı kilitlenir; geri dönmek için yeniden doğrulama gerekir.
  ///
  /// Konum izni hiç sorulmadıysa önce burada, ebeveyn modundayken istenir:
  /// çocuk modunda izin penceresi açılmaz.
  Future<void> switchToChild(String childId) async {
    final location = _ref.read(locationServiceProvider);
    if (await location.access() == LocationAccess.notAsked) {
      await location.requestWhenInUse();
    }
    await _ref
        .read(pairedChildIdProvider.notifier)
        .useChildOnThisDevice(childId);
    _ref.read(parentUnlockedProvider.notifier).lock();
    await _ref.read(deviceModeProvider.notifier).select(DeviceMode.child);
  }

  /// Çağıran, ebeveyni önceden doğrulamış olmalıdır (Face ID veya PIN).
  Future<void> switchToParent() async {
    _ref.read(parentUnlockedProvider.notifier).unlock();
    await _ref.read(deviceModeProvider.notifier).select(DeviceMode.parent);
  }
}

final modeSwitcherProvider = Provider<ModeSwitcher>(ModeSwitcher.new);
