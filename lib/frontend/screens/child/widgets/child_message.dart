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

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 96)),
            const SizedBox(height: AppSpacing.lg),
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
  }
}
