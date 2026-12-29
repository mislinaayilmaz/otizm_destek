import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Başka bir telefona girilecek veya onunla karşılaştırılacak kod.
class BigCode extends StatelessWidget {
  const BigCode(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.lg,
      vertical: AppSpacing.md,
    ),
    decoration: BoxDecoration(
      color: AppColors.primarySoft,
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    // Büyük yazı ayarında kod iki satıra bölünmesin.
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: SelectableText(
        code,
        maxLines: 1,
        style: const TextStyle(
          fontSize: 40,
          letterSpacing: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    ),
  );
}
