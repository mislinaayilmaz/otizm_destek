import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// Turun neresinde olunduğunu gösteren noktalar: çocuk oyunun ne zaman
/// biteceğini görür (öngörülebilirlik).
class RoundDots extends StatelessWidget {
  const RoundDots({super.key, required this.current, required this.total});

  /// 1'den başlar.
  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.strings.gameRound(total, current),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 1; i <= total; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 5),
              width: i == current ? 28 : 12,
              height: 12,
              decoration: BoxDecoration(
                color: i <= current
                    ? AppColors.childText
                    : AppColors.childTextSoft.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
        ],
      ),
    );
  }
}

/// Yönerge satırı + "tekrar dinle" düğmesi.
class GameInstruction extends StatelessWidget {
  const GameInstruction({
    super.key,
    required this.text,
    required this.onListen,
  });

  final String text;
  final VoidCallback onListen;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        ChildRoundButton(
          icon: Icons.volume_up_rounded,
          label: context.strings.calmReplay,
          onTap: onListen,
        ),
      ],
    );
  }
}

/// "Harika!" / "Tekrar deneyelim" satırı; yer kaplaması sabit, ekran zıplamaz.
class GameFeedback extends StatelessWidget {
  const GameFeedback({super.key, required this.text, required this.positive});

  final String? text;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Center(
        child: Text(
          text ?? '',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: positive ? AppColors.childSuccess : AppColors.gentleWarning,
          ),
        ),
      ),
    );
  }
}

/// Oyun sonu ekranı.
class GameFinished extends StatelessWidget {
  const GameFinished({super.key, required this.stars, required this.onReplay});

  final int stars;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ChildUi.dockClearance),
      child: ChildMessage(
        emoji: '🎉',
        title: context.strings.gameDoneTitle,
        message: stars > 0
            ? context.strings.gameStarsWon(stars)
            : context.strings.gameTriedWell,
        actions: [
          ChildButton(
            label: context.strings.gamePlayAgain,
            onPressed: onReplay,
          ),
          ChildButton(
            label: context.strings.gameOther,
            secondary: true,
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}
