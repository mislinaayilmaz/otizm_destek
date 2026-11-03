import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/logic/matching_game.dart';
import 'package:otizm_destek/backend/models/activity_type.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

class MatchingGameScreen extends StatelessWidget {
  const MatchingGameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Oyun gövdesi ActivityScope'un içinde olmalı ki cevapları sayabilsin.
    return const ChildPage(
      activity: ActivityType.matching,
      body: _MatchingGameBody(),
    );
  }
}

class _MatchingGameBody extends ConsumerStatefulWidget {
  const _MatchingGameBody();

  @override
  ConsumerState<_MatchingGameBody> createState() => _MatchingGameBodyState();
}

class _MatchingGameBodyState extends ConsumerState<_MatchingGameBody> {
  static const _roundsPerGame = 5;
  static const _pauseAfterCorrect = Duration(milliseconds: 1500);

  late final MatchingGame _game;
  late MatchingRound _round;
  int _roundNumber = 1;
  int _earnedStars = 0;
  final Set<String> _wrongPicks = {};
  String? _feedback;
  bool _waiting = false;
  Timer? _nextRoundTimer;

  @override
  void initState() {
    super.initState();
    final difficulty =
        ref.read(currentChildProvider).value?.settings.difficulty ?? 1;
    _game = MatchingGame(difficulty: difficulty);
    _round = _game.nextRound();
  }

  @override
  void dispose() {
    _nextRoundTimer?.cancel();
    super.dispose();
  }

  bool get _finished => _roundNumber > _roundsPerGame;

  void _pick(String picture) {
    if (_waiting) return;
    final isCorrect = picture == _round.target;
    ActivityScope.trackerOf(context)?.recordAnswer(isCorrect: isCorrect);

    if (!isCorrect) {
      // Ceza yok, hata sesi yok: yalnızca nazik bir yönlendirme.
      setState(() {
        _wrongPicks.add(picture);
        _feedback = 'Tekrar deneyelim';
      });
      return;
    }

    ref
        .read(childRepositoryProvider)
        .addStars(ref.read(pairedChildIdProvider)!, 1);
    ref.read(speechServiceProvider).speak('Harika!');
    setState(() {
      _earnedStars++;
      _feedback = 'Harika! 🌟';
      _waiting = true;
    });
    _nextRoundTimer = Timer(_pauseAfterCorrect, () {
      if (!mounted) return;
      setState(() {
        _roundNumber++;
        _round = _game.nextRound();
        _wrongPicks.clear();
        _feedback = null;
        _waiting = false;
      });
    });
  }

  void _restart() => setState(() {
    _roundNumber = 1;
    _earnedStars = 0;
    _round = _game.nextRound();
    _wrongPicks.clear();
    _feedback = null;
  });

  @override
  Widget build(BuildContext context) {
    if (_finished) return _finishedView();

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        ChildUi.calmButtonClearance,
      ),
      child: Column(
        children: [
          Text(
            'Aynısını bul  ·  $_roundNumber / $_roundsPerGame',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.childSurface,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Text(_round.target, style: const TextStyle(fontSize: 96)),
          ),
          SizedBox(
            height: 56,
            child: Center(
              child: Text(
                _feedback ?? '',
                style: TextStyle(
                  fontSize: 24,
                  color: _waiting ? AppColors.success : AppColors.gentleWarning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              children: [
                for (final picture in _round.options)
                  BigCardButton(
                    emoji: picture,
                    label: '',
                    emojiSize: 64,
                    color: AppColors.calmLavender,
                    // Yanlış seçilen kart soluklaşır, tekrar seçilemez.
                    onTap: _wrongPicks.contains(picture)
                        ? null
                        : () => _pick(picture),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _finishedView() {
    return ChildMessage(
      emoji: '🎉',
      title: 'Oyun bitti!',
      message: '⭐ × $_earnedStars',
      actions: [
        ChildButton(label: 'Tekrar oyna', onPressed: _restart),
        ChildButton(
          label: 'Ana ekran',
          secondary: true,
          onPressed: () => context.go(Routes.childHome),
        ),
      ],
    );
  }
}
