import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Çocuk ekranlarındaki geniş eylem butonu ("Bitti", "Tekrar oyna", "Ana ekran").
///
/// [secondary] butonlar dolgusuz çizilir; böylece ekranda her zaman tek bir
/// belirgin seçenek olur.
class ChildButton extends StatelessWidget {
  const ChildButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color,
    this.secondary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    const size = Size.fromHeight(ChildUi.minTouchSize + 8);
    const textStyle = TextStyle(fontSize: 22, fontWeight: FontWeight.w600);
    final child = icon == null
        ? Text(label)
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32),
              const SizedBox(width: AppSpacing.sm),
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    if (secondary) {
      return OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: size,
          textStyle: textStyle,
          foregroundColor: AppColors.childText,
        ),
        onPressed: onPressed,
        child: child,
      );
    }
    return FilledButton(
      style: FilledButton.styleFrom(
        minimumSize: size,
        textStyle: textStyle,
        backgroundColor: color,
        foregroundColor: color == null ? null : AppColors.childText,
      ),
      onPressed: onPressed,
      child: child,
    );
  }
}
