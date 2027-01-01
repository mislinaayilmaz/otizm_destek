import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/content/interests.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// İlgi alanı adı, listedeyse resmiyle ve uygulamanın dilinde.
class InterestLabel extends StatelessWidget {
  const InterestLabel(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    final interest = Interests.byName(name);
    final language = Localizations.localeOf(context).languageCode;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (interest != null) ...[
          ExcludeSemantics(child: Text(interest.emoji)),
          const SizedBox(width: AppSpacing.xs + 2),
        ],
        Flexible(child: Text(interest?.label(language) ?? name)),
      ],
    );
  }
}
