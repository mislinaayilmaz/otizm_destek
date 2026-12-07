import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:otizm_destek/backend/config/app_config.dart';
import 'package:otizm_destek/backend/models/device_mode.dart';

/// Yalnızca bu cihaza ait ayarlar (buluta gönderilmez).
class LocalStorage {
  LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _deviceModeKey = 'device_mode';
  static const _pairedChildKey = 'paired_child_id';
  static const _parentPinKey = 'parent_pin';
  static const _biometricKey = 'biometric_enabled';
  static const _usagePrefix = 'usage_minutes_';
  static const _locationSetupKey = 'location_setup';
  static const _sharedPhoneKey = 'shared_phone';

  DeviceMode get deviceMode {
    final name = _prefs.getString(_deviceModeKey);
    return DeviceMode.values.asNameMap()[name] ?? DeviceMode.unset;
  }

  Future<void> setDeviceMode(DeviceMode mode) =>
      _prefs.setString(_deviceModeKey, mode.name);

  /// Çocuk cihazının bağlı olduğu çocuk profili.
  String? get pairedChildId => _prefs.getString(_pairedChildKey);

  Future<void> setPairedChildId(String? childId) => childId == null
      ? _prefs.remove(_pairedChildKey)
      : _prefs.setString(_pairedChildKey, childId);

  /// Çocuk modundan çıkış ve ayarlar için ebeveyn PIN'i.
  ///
  /// TODO(güvenlik): flutter_secure_storage'a taşınmalı.
  /// Çocuk cihazında konum izni kurulumu tamamlandı mı? Kayıt yoksa
  /// (yeni eşleşme veya bu özellikten önce eşleşmiş cihaz) tamamlanmamış sayılır.
  bool get locationSetupDone => _prefs.getString(_locationSetupKey) == 'done';

  Future<void> setLocationSetupDone(bool done) => done
      ? _prefs.setString(_locationSetupKey, 'done')
      : _prefs.remove(_locationSetupKey);

  /// Çocuk modu ebeveynin telefonunda mı açık (aynı telefon)?
  bool get sharedPhone => _prefs.getBool(_sharedPhoneKey) ?? false;

  Future<void> setSharedPhone(bool shared) =>
      _prefs.setBool(_sharedPhoneKey, shared);

  String get parentPin =>
      _prefs.getString(_parentPinKey) ?? AppConfig.defaultParentPin;

  Future<void> setParentPin(String pin) => _prefs.setString(_parentPinKey, pin);

  /// Ebeveyn alanı Face ID ile mi açılsın? Kapalıysa yalnızca PIN sorulur.
  bool get biometricEnabled => _prefs.getBool(_biometricKey) ?? true;

  Future<void> setBiometricEnabled(bool enabled) =>
      _prefs.setBool(_biometricKey, enabled);

  /// O gün çocuk modunda geçen dakika (ekran süresi sınırı için).
  int usedMinutesOn(DateTime day) => _prefs.getInt(_usageKey(day)) ?? 0;

  Future<void> setUsedMinutesOn(DateTime day, int minutes) =>
      _prefs.setInt(_usageKey(day), minutes);

  String _usageKey(DateTime day) =>
      '$_usagePrefix${day.year}-${day.month}-${day.day}';
}

/// `main.dart` içinde gerçek [SharedPreferences] ile override edilir.
final localStorageProvider = Provider<LocalStorage>(
  (ref) => throw UnimplementedError('localStorageProvider override edilmeli'),
);
