import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';

import 'location_setup_controller.dart';

/// Çocuk cihazının bağlı olduğu çocuk profilinin kimliği; `null` ise eşleşmemiş.
class PairingController extends Notifier<String?> {
  @override
  String? build() => ref.watch(localStorageProvider).pairedChildId;

  /// Kod doğruysa cihazı o çocuğa bağlar ve `true` döner.
  Future<bool> pair(String code) async {
    final childId = await ref.read(childRepositoryProvider).pairDevice(code);
    if (childId == null) return false;
    final storage = ref.read(localStorageProvider);
    await storage.setPairedChildId(childId);
    // Ayrı çocuk cihazı: konum izni kurulum ekranında istenir.
    await storage.setSharedPhone(false);
    await ref.read(locationSetupNeededProvider.notifier).restart();
    state = childId;
    return true;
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
    await ref.read(localStorageProvider).setPairedChildId(null);
    state = null;
  }
}

final pairedChildIdProvider = NotifierProvider<PairingController, String?>(
  PairingController.new,
);
