import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Çocuk ekranlarında kullanılan büyük, resimli kart.
///
/// Büyük dokunma alanı, yumuşak renk ve tek bir net etiket taşır.
class BigCardButton extends StatelessWidget {
  const BigCardButton({
    super.key,
    required this.emoji,
    required this.label,
    required this.onTap,
    this.color = AppColors.sky,
    this.emojiSize = 56,
  });

  final String emoji;
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final double emojiSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: color.withValues(alpha: onTap == null ? 0.35 : 1),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: ChildUi.minTouchSize,
              minHeight: ChildUi.minTouchSize,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Kart küçük ekranlarda daralınca resim de orantılı küçülür;
                  // etiket her zaman okunur boyutta kalır.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ExcludeSemantics(
                        child: Text(
                          emoji,
                          style: TextStyle(fontSize: emojiSize),
                        ),
                      ),
                    ),
                  ),
                  if (label.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    // Dar kartta kelime ortadan bölünmesin ("İstiyoru-m");
                    // etiket tek satırda kalır, gerekirse küçülür.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: AppColors.childText,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
