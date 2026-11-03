import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Form ve listelerde bölüm başlığı ("Ekran süresi", "Duygu günlüğü"...).
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.sm),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
