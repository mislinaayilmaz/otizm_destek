import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';

/// Yuvarlak, yumuşak renkli zemin üzerinde emoji avatar.
class AvatarBadge extends StatelessWidget {
  const AvatarBadge(
    this.emoji, {
    super.key,
    this.size = 48,
    this.color = AppColors.peach,
    this.ring,
  });

  final String emoji;
  final double size;
  final Color color;

  /// Seçili/çevrimiçi durumu için dış halka rengi.
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: ring == null ? null : Border.all(color: ring!, width: 3),
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.52)),
    );
  }
}
