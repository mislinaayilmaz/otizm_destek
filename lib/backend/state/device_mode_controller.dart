import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/device_mode.dart';

/// Bu cihazın modunu (ebeveyn / çocuk) tutar ve kalıcı olarak saklar.
class DeviceModeController extends Notifier<DeviceMode> {
  @override
  DeviceMode build() => ref.watch(localStorageProvider).deviceMode;

  Future<void> select(DeviceMode mode) async {
    await ref.read(localStorageProvider).setDeviceMode(mode);
    state = mode;
  }
}

final deviceModeProvider = NotifierProvider<DeviceModeController, DeviceMode>(
  DeviceModeController.new,
);
