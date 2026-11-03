import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Her çocuk ekranının altında aynı yerde duran iki büyük düğme:
/// Sakinleş (zor anlar için) ve Yardım (ebeveyne acil haber).
class ChildDock extends StatelessWidget {
  const ChildDock({super.key, this.showCalm = true});

  /// Sakinleşme ekranındayken kendi düğmesi gizlenir.
  final bool showCalm;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Container(
          height: ChildUi.dockHeight,
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          decoration: BoxDecoration(
            color: AppColors.childSurface,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: [
              BoxShadow(
                color: AppColors.childText.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              if (showCalm) ...[
                Expanded(
                  child: _DockButton(
                    emoji: ActivityType.calm.emoji,
                    label: 'Sakinleş',
                    color: AppColors.aqua,
                    onTap: () =>
                        context.go(Routes.childActivity(ActivityType.calm)),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
              ],
              Expanded(
                child: _DockButton(
                  emoji: '🆘',
                  label: 'Yardım',
                  color: AppColors.help,
                  onTap: () => context.go(Routes.childHelp),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockButton extends StatelessWidget {
  const _DockButton({
    required this.emoji,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: Text(emoji, style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.childText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
