import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Form altındaki hata mesajı; mesaj yoksa yer kaplamaz.
class ErrorText extends StatelessWidget {
  const ErrorText(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Text(
        message!,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}
