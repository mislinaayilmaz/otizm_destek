import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/logic/games/sequence_game.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'game_mixin.dart';
import 'game_widgets.dart';

/// Sırala: rutin adımlarını doğru sırayla seç. Yerleşen adım üstteki boş
/// kutuya geçer; çocuk dizinin dolduğunu görür.
class SequenceGameView extends ConsumerStatefulWidget {
  const SequenceGameView({super.key});

  @override
  ConsumerState<SequenceGameView> createState() => _SequenceGameViewState();
}

class _SequenceGameViewState extends ConsumerState<SequenceGameView>
    with GameHelpers {
  static const _rounds = 3;

  late final SequenceGame _game = SequenceGame(
    difficulty: difficulty,
    strings: ref.read(stringsProvider),
  );
  late SequenceRound _round = _game.nextRound();
  int _roundNumber = 1;
  int _stars = 0;
  String? _feedback;
  bool _waiting = false;
  Timer? _next;

  String get _instruction => context.strings.sequenceSpoken(_round.title);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => speak(_instruction));
  }

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  void _tap(SequenceStep step) {
    if (_waiting) return;
    switch (_round.tap(step)) {
      case SequenceTapResult.wrong:
        tracker?.recordWrong(_round.mistake(step));
        setState(() => _feedback = context.strings.gameTryAgain);
        speak(context.strings.gameTryAgain);
      case SequenceTapResult.correct:
        setState(() => _feedback = null);
        speak(step.label);
      case SequenceTapResult.completed:
        recordCorrect();
        if (_roundNumber == _rounds) tracker?.recordCompleted();
        speak(context.strings.sequenceDone(step.label));
        setState(() {
          _stars++;
          _feedback = context.strings.gameGreatStar;
          _waiting = true;
        });
        _next = Timer(ChildUi.pauseAfterCorrect * 2, () {
          if (!mounted) return;
          setState(() {
            _roundNumber++;
            _round = _game.nextRound();
            _feedback = null;
            _waiting = false;
          });
          if (_roundNumber <= _rounds) speak(_instruction);
        });
    }
  }

  void _restart() {
    setState(() {
      _roundNumber = 1;
      _stars = 0;
      _round = _game.nextRound();
      _feedback = null;
    });
    speak(_instruction);
  }

  @override
  Widget build(BuildContext context) {
    if (_roundNumber > _rounds) {
      return GameFinished(stars: _stars, onReplay: _restart);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        ChildUi.dockClearance,
      ),
      child: Column(
        children: [
          RoundDots(current: _roundNumber, total: _rounds),
          const SizedBox(height: AppSpacing.md),
          GameInstruction(
            text: _round.title,
            onListen: () => speak(_instruction),
          ),
          const SizedBox(height: AppSpacing.md),
          // Sıra kutuları: 1, 2, 3… doldukça adımın resmi görünür.
          Row(
            children: [
              for (var i = 0; i < _round.ordered.length; i++)
                Expanded(
                  child: Container(
                    height: 84,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i < _round.placed
                          ? AppColors.mint
                          : AppColors.childSurface,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: i == _round.placed
                            ? AppColors.childText
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      i < _round.placed ? _round.ordered[i].emoji : '${i + 1}',
                      style: TextStyle(
                        fontSize: i < _round.placed ? 40 : 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.childTextSoft,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          GameFeedback(text: _feedback, positive: _waiting),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 1.25,
              children: [
                for (final step in _round.shuffled)
                  BigCardButton(
                    emoji: step.emoji,
                    label: step.label,
                    emojiSize: 52,
                    color: AppColors.butter,
                    onTap: _round.isPlaced(step) ? null : () => _tap(step),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
