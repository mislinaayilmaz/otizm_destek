import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/content/interests.dart';
import 'package:otizm_destek/backend/logic/games/choice_games.dart';
import 'package:otizm_destek/backend/logic/games/game_kind.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

import 'game_mixin.dart';
import 'game_widgets.dart';

/// "Doğru olanı seç" oyunları: Aynısını Bul, Renkler, Duygular, Sayalım.
class ChoiceGameView extends ConsumerStatefulWidget {
  const ChoiceGameView({super.key, required this.kind});

  final GameKind kind;

  @override
  ConsumerState<ChoiceGameView> createState() => _ChoiceGameViewState();
}

class _ChoiceGameViewState extends ConsumerState<ChoiceGameView>
    with GameHelpers {
  late final ChoiceGame _game = switch (widget.kind) {
    GameKind.colors => ColorGame(difficulty: difficulty),
    GameKind.emotions => EmotionGame(difficulty: difficulty),
    GameKind.counting => CountingGame(difficulty: difficulty),
    _ => MatchingGame(
      difficulty: difficulty,
      favorites: Interests.pictures(
        ref.read(currentChildProvider).value?.interests ?? const [],
      ),
    ),
  };
  late ChoiceRound _round = _game.nextRound();
  int _roundNumber = 1;
  int _stars = 0;
  final Set<String> _wrongPicks = {};
  String? _feedback;
  bool _waiting = false;
  Timer? _next;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => speak(_round.instruction),
    );
  }

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  bool get _finished => _roundNumber > roundsPerGame;

  void _pick(ChoiceOption option) {
    if (_waiting) return;
    if (!_round.isCorrect(option.id)) {
      tracker?.recordWrong(_round.mistake(option));
      // Ceza yok, hata sesi yok: yalnızca nazik bir yönlendirme.
      setState(() {
        _wrongPicks.add(option.id);
        _feedback = 'Tekrar deneyelim';
      });
      speak('Tekrar deneyelim');
      return;
    }

    recordCorrect();
    if (_roundNumber == roundsPerGame) tracker?.recordCompleted();
    speak('Harika!');
    setState(() {
      _stars++;
      _feedback = 'Harika! 🌟';
      _waiting = true;
    });
    _next = Timer(ChildUi.pauseAfterCorrect, () {
      if (!mounted) return;
      setState(() {
        _roundNumber++;
        _round = _game.nextRound();
        _wrongPicks.clear();
        _feedback = null;
        _waiting = false;
      });
      if (!_finished) speak(_round.instruction);
    });
  }

  void _restart() {
    setState(() {
      _roundNumber = 1;
      _stars = 0;
      _round = _game.nextRound();
      _wrongPicks.clear();
      _feedback = null;
    });
    speak(_round.instruction);
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return GameFinished(stars: _stars, onReplay: _restart);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        ChildUi.dockClearance,
      ),
      child: Column(
        children: [
          RoundDots(current: _roundNumber, total: roundsPerGame),
          const SizedBox(height: AppSpacing.md),
          GameInstruction(
            text: _round.instruction,
            onListen: () => speak(_round.instruction),
          ),
          const SizedBox(height: AppSpacing.md),
          _Prompt(round: _round),
          GameFeedback(text: _feedback, positive: _waiting),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 1.25,
              children: [
                for (final option in _round.options)
                  BigCardButton(
                    emoji: option.emoji ?? option.label ?? '',
                    label: option.emoji != null ? (option.label ?? '') : '',
                    emojiSize: 60,
                    color: AppColors.lavender,
                    // Yanlış seçilen kart soluklaşır, tekrar seçilemez.
                    onTap: _wrongPicks.contains(option.id)
                        ? null
                        : () => _pick(option),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Turun büyük gösterimi: resim(ler), renk veya söz.
class _Prompt extends StatelessWidget {
  const _Prompt({required this.round});

  final ChoiceRound round;

  @override
  Widget build(BuildContext context) {
    final color = round.promptColor;
    final emoji = round.promptEmoji;
    final many = emoji != null && emoji.contains(' ');

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 120),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.childSurface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (color != null)
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: Color(color),
                shape: BoxShape.circle,
              ),
            ),
          if (emoji != null)
            many
                ? Wrap(
                    alignment: WrapAlignment.center,
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      for (final e in emoji.split(' '))
                        Text(e, style: const TextStyle(fontSize: 44)),
                    ],
                  )
                : Text(emoji, style: const TextStyle(fontSize: 88)),
          if (round.promptLabel != null && emoji == null) ...[
            if (color != null) const SizedBox(height: AppSpacing.sm),
            Text(
              round.promptLabel!,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ],
      ),
    );
  }
}
