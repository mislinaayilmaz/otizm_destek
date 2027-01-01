import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// Ebeveynin kapattığı bölüme bir yoldan gelinirse (ör. bölüm açıkken
/// kapatıldıysa) gösterilir: ne olduğunu söyler, ana sayfaya döndürür.
class ClosedSectionScreen extends StatelessWidget {
  const ClosedSectionScreen({super.key, required this.section});

  final ActivityType section;

  @override
  Widget build(BuildContext context) {
    return ChildPage(
      title: section.label(context.strings),
      emoji: section.emoji,
      body: Padding(
        padding: const EdgeInsets.only(bottom: ChildUi.dockClearance),
        child: ChildMessage(
          emoji: '☁️',
          title: context.strings.sectionClosedTitle,
          message: context.strings.sectionClosedHint,
          actions: [
            ChildButton(
              label: context.strings.homePage,
              color: AppColors.sky,
              onPressed: () => context.go(Routes.childHome),
            ),
          ],
        ),
      ),
    );
  }
}
