import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/games/memory_game.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'game_mixin.dart';
import 'game_widgets.dart';

/// Hafıza: kapalı kartları açıp eşleri bul.
class MemoryGameView extends ConsumerStatefulWidget {
  const MemoryGameView({super.key});

  @override
  ConsumerState<MemoryGameView> createState() => _MemoryGameViewState();
}

class _MemoryGameViewState extends ConsumerState<MemoryGameView>
    with GameHelpers {
  /// Eşleşmeyen kartlar bu sürenin sonunda sakince kapanır.
  static const _hideDelay = Duration(milliseconds: 1100);

  late MemoryBoard _board = MemoryBoard(difficulty: difficulty);
  int _stars = 0;
  String? _feedback;
  bool _finished = false;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => speak(context.strings.memorySpoken),
    );
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _flip(int index) {
    final result = _board.flip(index);
    switch (result) {
      case FlipResult.ignored:
      case FlipResult.first:
        setState(() => _feedback = null);
      case FlipResult.match:
        tracker?.recordTry();
        recordCorrect();
        if (_board.isComplete) tracker?.recordCompleted();
        setState(() {
          _stars++;
          _feedback = context.strings.memoryFoundStar;
        });
        speak(
          _board.isComplete
              ? context.strings.memoryAll
              : context.strings.memoryFound,
        );
        // Son eşleşmeden sonra kısa bir sevinç anı, ardından bitiş ekranı.
        if (_board.isComplete) {
          _hide = Timer(ChildUi.pauseAfterCorrect, () {
            if (mounted) setState(() => _finished = true);
          });
        }
      case FlipResult.mismatch:
        // Kartları açıp bakmak oyunun kendisidir; yanlış sayılmaz.
        tracker?.recordTry();
        setState(() => _feedback = context.strings.gameTryAgain);
        _hide = Timer(_hideDelay, () {
          if (mounted) setState(_board.hideUnmatched);
        });
    }
  }

  void _restart() {
    setState(() {
      _board = MemoryBoard(difficulty: difficulty);
      _stars = 0;
      _feedback = null;
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return GameFinished(stars: _stars, onReplay: _restart);
    final columns = _board.cards.length <= 6 ? 3 : 4;
    final animate = !MediaQuery.of(context).disableAnimations;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        ChildUi.dockClearance,
      ),
      child: Column(
        children: [
          Text(
            context.strings.memoryTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          GameFeedback(
            text: _feedback,
            positive: _feedback != context.strings.gameTryAgain,
          ),
          Expanded(
            child: GridView.count(
              crossAxisCount: columns,
              mainAxisSpacing: AppSpacing.sm + 4,
              crossAxisSpacing: AppSpacing.sm + 4,
              childAspectRatio: 0.85,
              children: [
                for (final (i, card) in _board.cards.indexed)
                  Semantics(
                    button: true,
                    label: card.faceUp || card.matched
                        ? card.emoji
                        : context.strings.memoryHidden,
                    child: Material(
                      color: card.matched
                          ? AppColors.mint
                          : card.faceUp
                          ? AppColors.childSurface
                          : AppColors.lavender,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        onTap: () => _flip(i),
                        child: AnimatedSwitcher(
                          duration: animate
                              ? const Duration(milliseconds: 220)
                              : Duration.zero,
                          transitionBuilder: (child, animation) =>
                              ScaleTransition(scale: animation, child: child),
                          child: Center(
                            key: ValueKey(card.faceUp || card.matched),
                            child: Text(
                              card.faceUp || card.matched ? card.emoji : '☁️',
                              style: TextStyle(
                                fontSize: card.faceUp || card.matched ? 46 : 32,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
