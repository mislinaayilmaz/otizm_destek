import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/device_mode.dart';

import 'device_mode_controller.dart';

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
