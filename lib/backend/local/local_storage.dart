import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:otizm_destek/backend/models/app_language.dart';
import 'package:otizm_destek/backend/models/child_settings.dart';

/// Yalnızca bu cihaza ait ayarlar (buluta gönderilmez).
class LocalStorage {
  LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _pairedChildKey = 'paired_child_id';
  static const _parentPinKey = 'parent_pin';
  static const _biometricKey = 'biometric_enabled';
  static const _usagePrefix = 'usage_minutes_';
  static const _locationSetupKey = 'location_setup';
  static const _sharedPhoneKey = 'shared_phone';
  static const _notificationsExplainedKey = 'notifications_explained';
  static const _languageKey = 'language';
  static const _settingsPrefix = 'child_settings_';

  /// Çocuk cihazının bağlı olduğu çocuk profili.
  String? get pairedChildId => _prefs.getString(_pairedChildKey);

  Future<void> setPairedChildId(String? childId) => childId == null
      ? _prefs.remove(_pairedChildKey)
      : _prefs.setString(_pairedChildKey, childId);

  /// Çocuk cihazında konum izni kurulumu tamamlandı mı? Kayıt yoksa
  /// (yeni eşleşme veya bu özellikten önce eşleşmiş cihaz) tamamlanmamış sayılır.
  bool get locationSetupDone => _prefs.getString(_locationSetupKey) == 'done';

  Future<void> setLocationSetupDone(bool done) => done
      ? _prefs.setString(_locationSetupKey, 'done')
      : _prefs.remove(_locationSetupKey);

  /// Çocuk modu ebeveynin telefonunda mı açık (aynı telefon)? Eski sürümün
  /// kaydında yazmaz; o zaman ebeveynin telefonu sayılır ve giriş istenir.
  bool get sharedPhone => _prefs.getBool(_sharedPhoneKey) ?? true;

  Future<void> setSharedPhone(bool shared) =>
      _prefs.setBool(_sharedPhoneKey, shared);

  /// Telefon çocuğun kendisinin mi (kodla eşleştirilmiş)? Öyleyse kayıtlı yüz
  /// çocuğun olabilir; ebeveyn yalnızca PIN ile doğrulanır.
  bool get isChildsOwnPhone => pairedChildId != null && !sharedPhone;

  /// Bildirim izninin neden gerektiği ebeveyne anlatıldı mı?
  bool get notificationsExplained =>
      _prefs.getBool(_notificationsExplainedKey) ?? false;

  Future<void> setNotificationsExplained() =>
      _prefs.setBool(_notificationsExplainedKey, true);

  AppLanguage get language =>
      AppLanguage.fromCode(_prefs.getString(_languageKey));

  Future<void> setLanguage(AppLanguage language) =>
      _prefs.setString(_languageKey, language.code);

  /// Eski sürümün burada düz metin sakladığı PIN; artık `ParentPin` şifreli
  /// bölmeye taşır ve bu kaydı siler.
  String? get oldParentPin => _prefs.getString(_parentPinKey);

  Future<void> removeOldParentPin() => _prefs.remove(_parentPinKey);

  /// Ebeveyn alanı Face ID ile mi açılsın? Kapalıysa yalnızca PIN sorulur.
  bool get biometricEnabled => _prefs.getBool(_biometricKey) ?? true;

  Future<void> setBiometricEnabled(bool enabled) =>
      _prefs.setBool(_biometricKey, enabled);

  /// Çocuğun bu telefonda son bilinen ayarları: internet yokken de kısıtlamalar
  /// geçerli kalsın.
  ChildSettings? lastSettings(String childId) {
    final saved = _prefs.getString('$_settingsPrefix$childId');
    if (saved == null) return null;
    try {
      return ChildSettings.fromMap(jsonDecode(saved) as Map<String, dynamic>);
    } on Object {
      return null; // Bozuk kayıt yok sayılır.
    }
  }

  Future<void> setLastSettings(String childId, ChildSettings settings) => _prefs
      .setString('$_settingsPrefix$childId', jsonEncode(settings.toMap()));

  /// O gün çocuğun sayılan ekran süresi, dakika (sınır için). Aynı telefonu
  /// kullanan kardeşlerin süresi ayrı tutulur.
  int usedMinutesOn(String childId, DateTime day) =>
      _prefs.getInt(_usageKey(childId, day)) ?? 0;

  Future<void> setUsedMinutesOn(String childId, DateTime day, int minutes) =>
      _prefs.setInt(_usageKey(childId, day), minutes);

  String _usageKey(String childId, DateTime day) =>
      '$_usagePrefix${childId}_${day.year}-${day.month}-${day.day}';
}

/// `main.dart` içinde gerçek [SharedPreferences] ile override edilir.
final localStorageProvider = Provider<LocalStorage>(
  (ref) => throw UnimplementedError('localStorageProvider override edilmeli'),
);
