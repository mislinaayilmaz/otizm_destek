import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/logic/screen_time_policy.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/mood_log.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Çocuğun ana ekranı.
///
/// Üstte Bulut "Bugün nasıl hissediyorsun?" diye sorar (modunu seç);
/// seçilen duygu doğrudan Bulut ile sohbeti o duyguya göre başlatır.
/// Altında ebeveynin açtığı bölümler her zaman aynı sırada durur.
class ChildHomeScreen extends ConsumerWidget {
  const ChildHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(currentChildProvider).value;
    final stars = child == null
        ? 0
        : ref.watch(childStatusProvider(child.id)).value?.stars ?? 0;
    final open = ref.watch(childSettingsProvider).enabledActivities;
    final tiles = [
      for (final a in ActivityType.homeTiles)
        if (open.contains(a)) a,
    ].take(ChildUi.maxHomeCards).toList();

    return PopScope(
      // Geri tuşu çocuğu uygulamadan çıkarmasın.
      canPop: false,
      child: Scaffold(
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
              Row(
                children: [
                  AvatarBadge(
                    child?.avatar ?? '🙂',
                    size: 56,
                    color: AppColors.peach,
                  ),
                  const SizedBox(width: AppSpacing.sm + 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.strings.hello,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.childTextSoft,
                          ),
                        ),
                        Text(
                          child?.name ?? '',
                          style: Theme.of(context).textTheme.headlineMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const ParentSwitchButton(),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _StarRow(stars: stars),
              const SizedBox(height: AppSpacing.lg),
              const _MoodCard(),
              const SizedBox(height: AppSpacing.lg),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 0.95,
                children: [for (final a in tiles) _HomeTile(activity: a)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs + 2,
        ),
        decoration: BoxDecoration(
          color: AppColors.butter,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          context.strings.childStars(stars),
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.childText,
          ),
        ),
      ),
    );
  }
}

/// "Modunu seç": Bulut sorar, çocuk bir yüze dokunur.
class _MoodCard extends ConsumerStatefulWidget {
  const _MoodCard();

  @override
  ConsumerState<_MoodCard> createState() => _MoodCardState();
}

class _MoodCardState extends ConsumerState<_MoodCard> {
  /// Konuşalım kapalıyken seçilen duygu.
  Emotion? _logged;

  /// Duygu Bulut'la sohbeti başlatır. Ebeveyn Konuşalım'ı kapattıysa çocuk
  /// burada kalır; duygusu yine rapora eklenir.
  void _choose(Emotion mood) {
    final settings = ref.read(childSettingsProvider);
    if (!ScreenTimePolicy.isClosed(ActivityType.companion, settings)) {
      context.go(Routes.companion(mood: mood));
      return;
    }
    if (_logged == mood) return;
    ref.read(moodLogProvider).add(mood);
    setState(() => _logged = mood);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md + 4),
      decoration: BoxDecoration(
        color: AppColors.childSurface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const BulutCharacter(size: 84),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  _logged == null
                      ? context.strings.moodQuestion
                      : context.strings.moodShared,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            // Varsayılan, ekranın alt payını da ekler: kartın altı boş kalır.
            padding: EdgeInsets.zero,
            mainAxisSpacing: AppSpacing.sm,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: 1.05,
            children: [
              for (final mood in Emotion.values)
                Semantics(
                  button: true,
                  label: mood.label(context.strings),
                  selected: _logged == mood,
                  child: Material(
                    color: _logged == mood
                        ? AppColors.sky
                        : AppColors.childBackground,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      onTap: () => _choose(mood),
                      // Büyük yazı ayarında da taşmasın: içerik orantılı küçülür.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ExcludeSemantics(
                              child: Text(
                                mood.emoji,
                                style: const TextStyle(fontSize: 40),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              mood.label(context.strings),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.childText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HomeTile extends StatelessWidget {
  const _HomeTile({required this.activity});

  final ActivityType activity;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: activity.label(context.strings),
      child: Material(
        color: activity.color,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          onTap: () => context.go(Routes.childActivity(activity)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.75),
                      shape: BoxShape.circle,
                    ),
                    child: ExcludeSemantics(
                      child: activity == ActivityType.companion
                          ? const BulutCharacter(size: 66)
                          : Text(
                              activity.emoji,
                              style: const TextStyle(fontSize: 46),
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm + 4),
                  Text(
                    activity.label(context.strings),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.childText,
                    ),
                  ),
                  Text(
                    activity.hint(context.strings),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.childTextSoft,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
