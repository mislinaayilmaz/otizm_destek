import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Büyük resim + başlık + açıklama + butonlar.
///
/// "Oyun bitti", "Mola zamanı", "Bugünkü adımların bitti" gibi tüm durum
/// ekranları aynı düzende görünür (öngörülebilirlik).
class ChildMessage extends StatelessWidget {
  const ChildMessage({
    super.key,
    required this.emoji,
    required this.title,
    this.message,
    this.actions = const [],
  });

  final String emoji;
  final String title;
  final String? message;

  /// Genellikle [ChildButton]'lar; alt alta dizilir.
  final List<Widget> actions;

  static const double _compactBelow = 360;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Dar alanda resim küçülür; yazının altı kesilmesin.
        final compact = constraints.maxHeight < _compactBelow;
        return Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: compact ? AppSpacing.sm : AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(emoji, style: TextStyle(fontSize: compact ? 56 : 96)),
                SizedBox(height: compact ? AppSpacing.sm : AppSpacing.lg),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium,
                ),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyLarge,
                  ),
                ],
                for (final action in actions) ...[
                  const SizedBox(height: AppSpacing.md),
                  action,
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
