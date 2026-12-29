import 'dart:math';

import 'package:otizm_destek/backend/models/mistake.dart';

class SequenceStep {
  const SequenceStep(this.emoji, this.label);

  final String emoji;
  final String label;
}

/// Günlük bir rutin; adımlar doğru sırasıyla tutulur.
class Routine {
  const Routine(this.title, this.steps);

  final String title;
  final List<SequenceStep> steps;
}

enum SequenceTapResult { correct, wrong, completed }

/// Sırala: karışık verilen adımları doğru sırayla seç.
///
/// Günlük rutinleri (el yıkama, diş fırçalama…) öğretir; görsel programdaki
/// "önce – sonra" düşüncesini oyunla pekiştirir.
class SequenceGame {
  SequenceGame({required int difficulty, Random? random})
    : _difficulty = difficulty.clamp(1, 3),
      _random = random ?? Random();

  static const routines = [
    Routine('Ellerimizi yıkayalım', [
      SequenceStep('💧', 'Islat'),
      SequenceStep('🧼', 'Sabunla'),
      SequenceStep('🙌', 'Ov'),
      SequenceStep('🚿', 'Durula'),
      SequenceStep('🧻', 'Kurula'),
    ]),
    Routine('Dişlerimizi fırçalayalım', [
      SequenceStep('🪥', 'Fırçayı al'),
      SequenceStep('🧴', 'Macun sür'),
      SequenceStep('😁', 'Fırçala'),
      SequenceStep('🥛', 'Çalkala'),
    ]),
    Routine('Giyinelim', [
      SequenceStep('👕', 'Tişört'),
      SequenceStep('👖', 'Pantolon'),
      SequenceStep('🧦', 'Çorap'),
      SequenceStep('👟', 'Ayakkabı'),
    ]),
    Routine('Uyku zamanı', [
      SequenceStep('🛁', 'Banyo'),
      SequenceStep('🩳', 'Pijama'),
      SequenceStep('📖', 'Masal'),
      SequenceStep('🌙', 'Uyku'),
    ]),
  ];

  final int _difficulty;
  final Random _random;

  /// Kolay: 3 adım, orta: 4, zor: rutinin tamamı.
  int get stepCount => _difficulty + 2;

  SequenceRound nextRound() {
    final routine = routines[_random.nextInt(routines.length)];
    final ordered = routine.steps.take(stepCount).toList();
    var shuffled = [...ordered]..shuffle(_random);
    // Karıştırma tesadüfen doğru sırayı verirse oyun anlamsızlaşır.
    while (shuffled.length > 1 && _sameOrder(shuffled, ordered)) {
      shuffled = [...ordered]..shuffle(_random);
    }
    return SequenceRound(routine.title, ordered, shuffled);
  }

  static bool _sameOrder(List<SequenceStep> a, List<SequenceStep> b) {
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) return false;
    }
    return true;
  }
}

class SequenceRound {
  SequenceRound(this.title, this.ordered, this.shuffled);

  final String title;
  final List<SequenceStep> ordered;

  /// Ekranda gösterilen karışık sıra.
  final List<SequenceStep> shuffled;

  /// Doğru yerleştirilen adım sayısı.
  int placed = 0;

  bool get isComplete => placed == ordered.length;
  SequenceStep? get next => isComplete ? null : ordered[placed];

  /// Sırası gelmeden dokunulan [step] için rapor satırı.
  Mistake mistake(SequenceStep step) => Mistake(
    question: '$title: ${placed + 1}. adım',
    picked: step.label,
    expected: next?.label ?? '',
  );

  bool isPlaced(SequenceStep step) =>
      ordered.indexWhere((s) => identical(s, step)) < placed;

  SequenceTapResult tap(SequenceStep step) {
    if (isComplete || !identical(step, ordered[placed])) {
      return SequenceTapResult.wrong;
    }
    placed++;
    return isComplete ? SequenceTapResult.completed : SequenceTapResult.correct;
  }
}
