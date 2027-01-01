import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/place_news.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'place_event_text.dart';

/// Kayıtlı yerlere giriş-çıkış ve hareketler, yeniden eskiye.
class MovementsCard extends ConsumerWidget {
  const MovementsCard({super.key, required this.childId});

  static const _shown = 8;

  final String childId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    final events =
        ref.watch(childStatusProvider(childId)).value?.placeEvents ??
        const <PlaceEvent>[];

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (events.isEmpty)
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(strings.movesEmpty, style: text.bodyMedium),
            ),
          for (final event in events.reversed.take(_shown))
            ListTile(
              dense: true,
              title: Text(
                placeEventText(context.strings, event),
                style: text.bodyLarge,
              ),
              trailing: Text(
                '${context.strings.day(event.at)} ${TimeFormat.hourMinute(event.at)}',
                style: text.bodyMedium,
              ),
            ),
          SwitchListTile(
            title: Text(strings.moveNotice),
            subtitle: Text(strings.moveNoticeDetail),
            value: ref.watch(movementNoticeProvider),
            onChanged: ref.read(movementNoticeProvider.notifier).set,
          ),
        ],
      ),
    );
  }
}
