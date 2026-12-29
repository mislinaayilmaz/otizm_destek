import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';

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
