import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// Ebeveyn sekmelerinin başlığı: geri düğmesi ana sayfaya döner.
///
/// Ana sayfa ebeveyn alanının köküdür; orada geri gitmek uygulamayı kapatmak
/// demek olduğu için ana sayfada bu başlık kullanılmaz.
class ParentTabHeader extends StatelessWidget {
  const ParentTabHeader(this.title, {super.key, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        IconButton(
          tooltip: context.strings.homePage,
          onPressed: () => context.go(Routes.parentHome),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: text.headlineSmall),
              if (subtitle != null) Text(subtitle!, style: text.bodyMedium),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
