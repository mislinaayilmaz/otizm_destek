import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/models/location_access.dart';
import 'package:otizm_destek/backend/services/location_service.dart';

import 'auth_controller.dart';
import 'device_mode_controller.dart';
import 'pairing_controller.dart';

/// Ebeveyn alanının bu oturumda açılıp açılmadığı.
///
/// Uygulama her açıldığında kilitli başlar. Şifreyle giriş yapılsa bile
/// ebeveyn alanına girmek için ayrıca Face ID (veya PIN) gerekir. Cihaz ebeveyn
/// modundan çıkınca da kendiliğinden kilitlenir.
class ParentLockController extends Notifier<bool> {
  @override
  bool build() {
    ref.listen(deviceModeProvider, (_, mode) {
      if (mode != DeviceMode.parent) lock();
    });
    return false;
  }

  void unlock() => state = true;
  void lock() => state = false;
}

final parentUnlockedProvider = NotifierProvider<ParentLockController, bool>(
  ParentLockController.new,
);

/// Telefonun rolünü değiştiren işlemler: ebeveyn ↔ çocuk modu, cihaz türü, çıkış.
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
    await _ref.read(deviceModeProvider.notifier).select(DeviceMode.child);
  }

  /// "Bu cihazı kim kullanacak?" ekranına döner. Telefon başka birine
  /// verilebileceği için eski çocuk eşleşmesi silinir.
  Future<void> chooseDeviceAgain() async {
    await _ref.read(pairedChildIdProvider.notifier).unpair();
    await _ref.read(deviceModeProvider.notifier).select(DeviceMode.unset);
  }

  /// Hesaptan çıkar. Bu telefondaki çocuk eşleşmesi de silinir; yoksa
  /// "Çocuğun cihazı" seçilince oturumsuz, Yardım'ı çalışmayan çocuk modu açılır.
  Future<void> signOut() async {
    _ref.read(parentUnlockedProvider.notifier).lock();
    await _ref.read(authControllerProvider.notifier).signOut();
    await _ref.read(pairedChildIdProvider.notifier).unpair();
  }

  /// Çağıran, ebeveyni önceden doğrulamış olmalıdır (Face ID veya PIN).
  Future<void> switchToParent() async {
    _ref.read(parentUnlockedProvider.notifier).unlock();
    await _ref.read(deviceModeProvider.notifier).select(DeviceMode.parent);
  }
}

final modeSwitcherProvider = Provider<ModeSwitcher>(ModeSwitcher.new);
