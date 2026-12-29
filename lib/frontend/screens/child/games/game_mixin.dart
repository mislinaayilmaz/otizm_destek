import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';

/// Oyun ekranlarının ortak yardımcıları: zorluk, ses, ödül ve kayıt.
mixin GameHelpers<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Ebeveynin "Kısıtlamalar"da seçtiği zorluk (1–3).
  int get difficulty => ref.read(childSettingsProvider).difficulty;

  void speak(String text) => ref.read(guideSpeechProvider).speak(text);

  /// Ebeveyn raporu için bu oturumun kaydı.
  SessionTracker? get tracker => ActivityScope.trackerOf(context);

  /// Doğru cevabı sayar ve bir yıldız verir.
  void recordCorrect() {
    tracker?.recordCorrect();
    final childId = ref.read(pairedChildIdProvider);
    if (childId != null) ref.read(childRepositoryProvider).addStars(childId, 1);
  }
}
