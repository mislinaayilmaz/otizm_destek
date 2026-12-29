import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/app_language.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

import 'local_storage.dart';

/// Bu telefonun dili. Bulut'un sesi ve dinlemesi de buna uyar.
class LanguageController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() => ref.watch(localStorageProvider).language;

  Future<void> change(AppLanguage language) async {
    state = language;
    await ref.read(localStorageProvider).setLanguage(language);
  }
}

final languageProvider = NotifierProvider<LanguageController, AppLanguage>(
  LanguageController.new,
);

/// Ekranı olmayan yerlerin metinleri (bildirimler, hata mesajları).
/// Ekranlar `context.strings` kullanır.
final stringsProvider = Provider<AppStrings>(
  (ref) => lookupAppStrings(Locale(ref.watch(languageProvider).code)),
);
