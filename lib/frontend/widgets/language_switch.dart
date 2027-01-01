import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/models/app_language.dart';

/// Uygulamanın dilini seçtirir; seçim hemen uygulanır ve bu telefonda kalır.
class LanguageSwitch extends ConsumerWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SegmentedButton<AppLanguage>(
      showSelectedIcon: false,
      segments: [
        for (final language in AppLanguage.values)
          ButtonSegment(value: language, label: Text(language.label)),
      ],
      selected: {ref.watch(languageProvider)},
      onSelectionChanged: (picked) =>
          ref.read(languageProvider.notifier).change(picked.single),
    );
  }
}
