import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/device_mode.dart';

/// Telefonu şu an kimin kullandığı (seçim ekranı / ebeveyn / çocuk).
class DeviceModeController extends Notifier<DeviceMode> {
  @override
  DeviceMode build() => DeviceMode.choosing;

  void select(DeviceMode mode) => state = mode;
}

final deviceModeProvider = NotifierProvider<DeviceModeController, DeviceMode>(
  DeviceModeController.new,
);
