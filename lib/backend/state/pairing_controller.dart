import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';

import 'location_setup_controller.dart';
import 'parent_pin.dart';

/// Çocuk cihazının bağlı olduğu çocuk profilinin kimliği; `null` ise eşleşmemiş.
class PairingController extends Notifier<String?> {
  @override
  String? build() => ref.watch(localStorageProvider).pairedChildId;

  /// Ebeveyn isteği onayladıktan sonra bu telefonu çocuğa bağlar.
  Future<void> completePairing(String childId) async {
    final storage = ref.read(localStorageProvider);
    await storage.setPairedChildId(childId);
    // Ayrı çocuk cihazı: konum izni kurulum ekranında istenir.
    await storage.setSharedPhone(false);
    await ref.read(locationSetupNeededProvider.notifier).restart();
    // Önceki eşleşmeden kalan çıkış PIN'i geçerli olmasın; kurulumda yenisi istenir.
    await ref.read(parentPinProvider).clear();
    state = childId;
  }

  /// Aynı telefonda ebeveynden çocuk moduna geçerken: kod gerekmez, çünkü
  /// ebeveyn bu çocuğun zaten sahibidir.
  Future<void> useChildOnThisDevice(String childId) async {
    final storage = ref.read(localStorageProvider);
    await storage.setPairedChildId(childId);
    await storage.setSharedPhone(true);
    ref.invalidate(locationSetupNeededProvider);
    state = childId;
  }

  Future<void> unpair() async {
    final storage = ref.read(localStorageProvider);
    final childId = state;
    if (childId != null && !storage.sharedPhone) {
      // Telefon ebeveynin listesinden de düşsün. İnternet yoksa bağlantı
      // gelince silinir; beklenmez.
      ref
          .read(childRepositoryProvider)
          .removeDevice(childId)
          .catchError((Object e) => debugPrint('Telefon silinemedi: $e'));
    }
    await storage.setPairedChildId(null);
    await storage.setSharedPhone(false);
    state = null;
  }
}

final pairedChildIdProvider = NotifierProvider<PairingController, String?>(
  PairingController.new,
);
