import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/logic/games/game_kind.dart';
import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'choice_game_view.dart';
import 'memory_game_view.dart';
import 'sequence_game_view.dart';

/// Tek bir oyunun sayfası. Oyunun gövdesi [ActivityScope] içinde olduğu için
/// doğru/yanlış sayıları ebeveyn raporlarına gider.
class GameScreen extends StatelessWidget {
  const GameScreen({super.key, required this.kind});

  final GameKind kind;

  @override
  Widget build(BuildContext context) {
    return ChildPage(
      title: kind.title(context.strings),
      emoji: kind.emoji,
      trackAs: ActivityType.games,
      trackItem: kind.name,
      body: switch (kind) {
        GameKind.sequence => const SequenceGameView(),
        GameKind.memory => const MemoryGameView(),
        _ => ChoiceGameView(kind: kind),
      },
    );
  }
}
