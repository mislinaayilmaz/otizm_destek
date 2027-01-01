import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/logic/games/game_kind.dart';
import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// Oyun seçimi: her oyun bir beceriye odaklanır.
class GamesHubScreen extends StatelessWidget {
  const GamesHubScreen({super.key});

  static const _colors = [
    AppColors.lavender,
    AppColors.peach,
    AppColors.butter,
    AppColors.sky,
    AppColors.mint,
    AppColors.rose,
  ];

  @override
  Widget build(BuildContext context) {
    return ChildPage(
      title: ActivityType.games.label(context.strings),
      emoji: ActivityType.games.emoji,
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          ChildUi.dockClearance,
        ),
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.9,
        children: [
          for (final (i, kind) in GameKind.values.indexed)
            Semantics(
              button: true,
              label: kind.title(context.strings),
              child: Material(
                color: _colors[i % _colors.length],
                borderRadius: BorderRadius.circular(AppRadius.xl),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  onTap: () => context.go(Routes.game(kind)),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.75),
                              shape: BoxShape.circle,
                            ),
                            child: ExcludeSemantics(
                              child: Text(
                                kind.emoji,
                                style: const TextStyle(fontSize: 48),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm + 4),
                          Text(
                            kind.title(context.strings),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.childText,
                            ),
                          ),
                          Text(
                            kind.instruction(context.strings),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.childTextSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
