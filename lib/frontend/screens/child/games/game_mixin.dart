import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';

/// Oyun ekranlarının ortak yardımcıları: zorluk, ses, ödül ve kayıt.
mixin GameHelpers<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Ebeveynin "Kısıtlamalar"da seçtiği zorluk (1–3).
  int get difficulty =>
      ref.read(currentChildProvider).value?.settings.difficulty ?? 1;

  void speak(String text) => ref.read(speechServiceProvider).speak(text);

  /// Cevabı ebeveyn raporu için sayar; doğruysa bir yıldız verir.
  void record({required bool correct}) {
    ActivityScope.trackerOf(context)?.recordAnswer(isCorrect: correct);
    if (!correct) return;
    final childId = ref.read(pairedChildIdProvider);
    if (childId != null) ref.read(childRepositoryProvider).addStars(childId, 1);
  }
}
