import 'dart:math';

import 'package:otizm_destek/backend/models/mistake.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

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
  SequenceGame({required int difficulty, required this.strings, Random? random})
    : _difficulty = difficulty.clamp(1, 3),
      _random = random ?? Random();

  final AppStrings strings;

  static List<Routine> routines(AppStrings strings) => [
    Routine(strings.routineHands, [
      SequenceStep('💧', strings.stepWet),
      SequenceStep('🧼', strings.stepSoap),
      SequenceStep('🙌', strings.stepRub),
      SequenceStep('🚿', strings.stepRinse),
      SequenceStep('🧻', strings.stepDry),
    ]),
    Routine(strings.routineTeeth, [
      SequenceStep('🪥', strings.stepTakeBrush),
      SequenceStep('🧴', strings.stepPaste),
      SequenceStep('😁', strings.stepBrush),
      SequenceStep('🥛', strings.stepRinseMouth),
    ]),
    Routine(strings.routineDress, [
      SequenceStep('👕', strings.stepShirt),
      SequenceStep('👖', strings.stepTrousers),
      SequenceStep('🧦', strings.stepSocks),
      SequenceStep('👟', strings.stepShoes),
    ]),
    Routine(strings.routineSleep, [
      SequenceStep('🛁', strings.stepBath),
      SequenceStep('🩳', strings.stepPyjamas),
      SequenceStep('📖', strings.stepStory),
      SequenceStep('🌙', strings.stepSleep),
    ]),
  ];

  late final _routines = routines(strings);
  final int _difficulty;
  final Random _random;

  /// Kolay: 3 adım, orta: 4, zor: rutinin tamamı.
  int get stepCount => _difficulty + 2;

  SequenceRound nextRound() {
    final routine = _routines[_random.nextInt(_routines.length)];
    final ordered = routine.steps.take(stepCount).toList();
    var shuffled = [...ordered]..shuffle(_random);
    // Karıştırma tesadüfen doğru sırayı verirse oyun anlamsızlaşır.
    while (shuffled.length > 1 && _sameOrder(shuffled, ordered)) {
      shuffled = [...ordered]..shuffle(_random);
    }
    return SequenceRound(strings, routine.title, ordered, shuffled);
  }

  static bool _sameOrder(List<SequenceStep> a, List<SequenceStep> b) {
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) return false;
    }
    return true;
  }
}

class SequenceRound {
  SequenceRound(this._strings, this.title, this.ordered, this.shuffled);

  final AppStrings _strings;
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
    question: _strings.gameSequenceStep(title, placed + 1),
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
