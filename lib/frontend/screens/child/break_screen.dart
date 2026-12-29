import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/logic/screen_time_policy.dart';
import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// Ekran süresi dolduğunda, izinli saatlerin veya kayıtlı yerin dışında
/// gösterilir.
///
/// Ani bir "kapandı" yerine sakin, açıklayıcı bir mola ekranı sunar.
/// Çocuğun ailesine ulaşmasını ve sakinleşmesini sağlayan bölümler burada da
/// açıktır; alttaki Yardım düğmesi de çalışır.
class BreakScreen extends StatelessWidget {
  const BreakScreen({super.key, required this.status, required this.sections});

  final ScreenTimeStatus status;

  /// Molada da açık kalan bölümler.
  final List<ActivityType> sections;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (emoji, message) = switch (status) {
      ScreenTimeStatus.limitReached => (
        '🌙',
        'Bugünlük ekran süresi bitti.\nYarın yine görüşürüz!',
      ),
      ScreenTimeStatus.outsidePlaces => ('🏡', context.strings.breakOutside),
      _ => ('🌙', 'Şimdi dinlenme zamanı.'),
    };

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            ChildUi.dockClearance,
          ),
          children: [
            const Align(
              alignment: Alignment.centerRight,
              child: ParentSwitchButton(),
            ),
            ExcludeSemantics(
              child: Text(
                emoji,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 80),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Mola zamanı',
              textAlign: TextAlign.center,
              style: text.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(message, textAlign: TextAlign.center, style: text.bodyLarge),
            const SizedBox(height: AppSpacing.xl),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 1.35,
              children: [
                for (final section in sections)
                  BigCardButton(
                    emoji: section.emoji,
                    label: section.label,
                    color: section.color,
                    onTap: () => context.go(Routes.childActivity(section)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
