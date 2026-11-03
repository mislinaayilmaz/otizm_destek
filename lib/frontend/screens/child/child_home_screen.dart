import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/activity_type.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Çocuğun ana ekranı: ebeveynin açtığı etkinlikler büyük kartlar halinde.
class ChildHomeScreen extends ConsumerWidget {
  const ChildHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(currentChildProvider).value;
    final stars = child == null
        ? 0
        : ref.watch(childStatusProvider(child.id)).value?.stars ?? 0;

    // Sıra her zaman aynı kalsın diye enum sırası kullanılır.
    final activities = [
      for (final a in ActivityType.values)
        if (child?.settings.enabledActivities.contains(a) ?? true) a,
    ].take(ChildUi.maxHomeCards).toList();

    return PopScope(
      // Geri tuşu çocuğu uygulamadan çıkarmasın.
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      child?.avatar ?? '🙂',
                      style: const TextStyle(fontSize: 44),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Merhaba ${child?.name ?? ''}',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    Text(
                      '⭐ $stars',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(width: 8),
                    const HoldToExitButton(),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    // Sağ alttaki sakinleşme butonu son kartın üstüne binmesin.
                    padding: const EdgeInsets.only(
                      bottom: ChildUi.calmButtonClearance,
                    ),
                    children: [
                      for (final activity in activities)
                        BigCardButton(
                          emoji: activity.emoji,
                          label: activity.label,
                          color: activity.color,
                          onTap: () =>
                              context.go(Routes.childActivity(activity)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
