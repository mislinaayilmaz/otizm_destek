import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/local/local_storage.dart';
import '../../../data/repositories/repository_providers.dart';

/// Çocuk cihazının bağlı olduğu çocuk profilinin kimliği; `null` ise eşleşmemiş.
class PairingController extends Notifier<String?> {
  @override
  String? build() => ref.watch(localStorageProvider).pairedChildId;

  /// Kod doğruysa cihazı o çocuğa bağlar ve `true` döner.
  Future<bool> pair(String code) async {
    final childId = await ref
        .read(childRepositoryProvider)
        .findChildByPairingCode(code);
    if (childId == null) return false;
    await ref.read(localStorageProvider).setPairedChildId(childId);
    state = childId;
    return true;
  }

  Future<void> unpair() async {
    await ref.read(localStorageProvider).setPairedChildId(null);
    state = null;
  }
}

final pairedChildIdProvider = NotifierProvider<PairingController, String?>(
  PairingController.new,
);
