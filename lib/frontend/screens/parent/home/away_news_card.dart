import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/place_news.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/parent/location/place_event_text.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// "Siz yokken": uygulama kapalıyken bildirim gelemez; o sırada olan giriş,
/// çıkış ve hareketler burada gösterilir.
class AwayNewsCard extends ConsumerWidget {
  const AwayNewsCard({super.key, required this.child});

  static const _shown = 3;

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final news = ref.watch(awayNewsProvider(child.id));
    if (news.isEmpty) return const SizedBox.shrink();
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    void markSeen() => ref
        .read(placeNewsSeenProvider(child.id).notifier)
        .markSeen(news.first.at);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        color: AppColors.warningSoft,
        borderColor: AppColors.warning,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.awayTitle, style: text.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            for (final event in news.take(_shown))
              Text(
                '${context.strings.day(event.at)} ${TimeFormat.hourMinute(event.at)}'
                ' · ${strings.eventTitle(child.name, placeEventText(context.strings, event))}',
                style: text.bodyLarge,
              ),
            if (news.length > _shown)
              Text(
                strings.awayMore(news.length - _shown),
                style: text.bodyMedium,
              ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref
                          .read(selectedChildIdProvider.notifier)
                          .select(child.id);
                      markSeen();
                      context.go(Routes.parentLocation);
                    },
                    child: Text(strings.seeLocation),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: markSeen,
                    child: Text(strings.ok),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
