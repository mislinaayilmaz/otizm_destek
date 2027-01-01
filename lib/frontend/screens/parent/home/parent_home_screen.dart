import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/mode_switcher.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'package:otizm_destek/frontend/screens/parent/widgets/child_presence.dart';
import 'package:otizm_destek/frontend/screens/parent/widgets/emergency.dart';
import 'package:otizm_destek/frontend/screens/parent/widgets/help_phone.dart';
import 'package:otizm_destek/frontend/screens/parent/widgets/notification_reminder.dart';
import 'package:otizm_destek/frontend/screens/parent/widgets/pairing_sheet.dart';

import 'away_news_card.dart';
import 'quick_action_tile.dart';

/// Ebeveyn ana sayfası: seçili çocuğun canlı durumu ve en sık işlemler.
class ParentHomeScreen extends ConsumerWidget {
  const ParentHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parent = ref.watch(authControllerProvider);
    final children = ref.watch(myChildrenProvider);
    final selected = ref.watch(selectedChildProvider);
    final firstName = (parent?.name ?? '').split(' ').first;

    return SafeArea(
      child: AsyncValueView(
        value: children,
        data: (list) => ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          children: [
            _Greeting(name: firstName),
            const SizedBox(height: AppSpacing.lg),
            for (final child in list) EmergencyBanner(child: child),
            for (final child in list) AwayNewsCard(child: child),
            if (list.isNotEmpty) const NotificationReminder(),
            if (list.isEmpty)
              const _NoChildYet()
            else ...[
              _ChildSelector(children: list, selectedId: selected?.id),
              const SizedBox(height: AppSpacing.md),
              _ChildHeroCard(child: selected!),
              const SizedBox(height: AppSpacing.md),
              _ChildModeSwitch(child: selected),
              if (selected.helpPhone == null) ...[
                const SizedBox(height: AppSpacing.md),
                HelpPhoneReminder(child: selected),
              ],
              SectionHeader(context.strings.quickActions),
              _QuickActions(child: selected),
              SectionHeader(context.strings.today),
              _TodayCard(child: selected),
            ],
          ],
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hour = DateTime.now().hour;
    final hello = hour < 12
        ? context.strings.goodMorning
        : hour < 18
        ? context.strings.goodAfternoon
        : context.strings.goodEvening;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${context.strings.day(DateTime.now())}, ${TimeFormat.hourMinute(DateTime.now())}',
          style: text.bodyMedium,
        ),
        const SizedBox(height: 2),
        Text(name.isEmpty ? hello : '$hello, $name', style: text.displaySmall),
      ],
    );
  }
}

class _NoChildYet extends StatelessWidget {
  const _NoChildYet();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: EmptyState(
        emoji: '👶',
        message: context.strings.firstChildTitle,
        detail: context.strings.firstChildHint,
        action: PrimaryButton(
          label: context.strings.childAdd,
          icon: Icons.add_rounded,
          onPressed: () => context.push(Routes.addChild),
        ),
      ),
    );
  }
}

/// Birden çok çocuk varsa aralarında geçiş; her zaman "ekle" düğmesi.
class _ChildSelector extends ConsumerWidget {
  const _ChildSelector({required this.children, required this.selectedId});

  final List<ChildProfile> children;
  final String? selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final child in children) ...[
            ChoiceChip(
              avatar: Text(child.avatar),
              label: Text(child.name),
              selected: child.id == selectedId,
              showCheckmark: false,
              selectedColor: AppColors.primarySoft,
              onSelected: (_) =>
                  ref.read(selectedChildIdProvider.notifier).select(child.id),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          ActionChip(
            avatar: const Icon(Icons.add_rounded, size: 18),
            label: Text(context.strings.add),
            onPressed: () => context.push(Routes.addChild),
          ),
        ],
      ),
    );
  }
}

/// Seçili çocuğun büyük durum kartı: şu an ne yapıyor, ne zaman görüldü.
class _ChildHeroCard extends ConsumerWidget {
  const _ChildHeroCard({required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final stars = ref.watch(childStatusProvider(child.id)).value?.stars ?? 0;

    return AppCard(
      color: AppColors.primary,
      borderColor: AppColors.primary,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AvatarBadge(child.avatar, size: 56, color: Colors.white),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.name,
                        style: text.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        context.strings.childSummary(child.age, stars),
                        style: text.bodyMedium?.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: context.strings.childEditAction,
                  color: Colors.white,
                  onPressed: () => context.push(Routes.childEdit(child.id)),
                  icon: const Icon(Icons.edit_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ChildPresencePill(childId: child.id),
            const SizedBox(height: AppSpacing.md),
            Text(
              context.strings.rightNow,
              style: text.labelMedium?.copyWith(
                color: Colors.white70,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ChildActivityText(
              childId: child.id,
              style: text.titleLarge?.copyWith(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bu telefonu seçili çocuk için çocuk moduna alan anahtar.
class _ChildModeSwitch extends ConsumerWidget {
  const _ChildModeSwitch({required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    Future<void> switchToChild() =>
        ref.read(modeSwitcherProvider).switchToChild(child.id);

    return AppCard(
      onTap: switchToChild,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: const Icon(
              Icons.child_care_rounded,
              color: AppColors.success,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.strings.switchToChild, style: text.titleMedium),
                Text(
                  context.strings.switchToChildHint,
                  style: text.bodyMedium?.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
          Switch(value: false, onChanged: (_) => switchToChild()),
        ],
      ),
    );
  }
}

class _QuickActions extends ConsumerWidget {
  const _QuickActions({required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(childDevicesProvider(child.id)).value ?? const [];
    final phones = devices.where((device) => device.approved).length;
    final tiles = [
      QuickActionTile(
        icon: Icons.location_on_rounded,
        title: context.strings.location,
        subtitle: context.strings.locationTileHint,
        tint: AppColors.primary,
        onTap: () => context.go(Routes.parentLocation),
      ),
      QuickActionTile(
        icon: Icons.mic_rounded,
        title: context.strings.walkie,
        subtitle: context.strings.walkieTileHint,
        tint: const Color(0xFFD9488F),
        onTap: () => context.go(Routes.parentWalkie),
      ),
      QuickActionTile(
        icon: Icons.view_agenda_rounded,
        title: context.strings.dailySchedule,
        subtitle: context.strings.scheduleTileHint,
        tint: AppColors.warning,
        onTap: () => context.push(Routes.childSchedule(child.id)),
      ),
      QuickActionTile(
        icon: Icons.lock_clock_rounded,
        title: context.strings.restrictions,
        subtitle: context.strings.restrictionsTileHint,
        tint: const Color(0xFF7C5CDB),
        onTap: () => context.push(Routes.childRestrictions(child.id)),
      ),
      QuickActionTile(
        icon: Icons.insights_rounded,
        title: context.strings.reports,
        subtitle: context.strings.lastSevenDays,
        tint: AppColors.success,
        onTap: () => context.push(Routes.childReports(child.id)),
      ),
      QuickActionTile(
        icon: Icons.phonelink_ring_rounded,
        title: context.strings.pairDevice,
        subtitle: phones == 0
            ? context.strings.connectPhone
            : context.strings.phonesConnected(phones),
        tint: AppColors.textSecondary,
        onTap: () => showPairingSheet(context, child),
      ),
    ];

    // Yükseklik yazı boyutu ayarıyla birlikte büyür; büyük yazıda taşmaz.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return GridView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.sm + 4,
        crossAxisSpacing: AppSpacing.sm + 4,
        mainAxisExtent: 96 + 48 * textScale,
      ),
      children: tiles,
    );
  }
}

/// Bugünün duygusu ve son etkinlikler.
class _TodayCard extends ConsumerWidget {
  const _TodayCard({required this.child});

  final ChildProfile child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final emotions = ref.watch(emotionsProvider(child.id)).value ?? const [];
    final sessions = ref.watch(sessionsProvider(child.id)).value ?? const [];
    final latestMood = emotions.firstOrNull;
    final recent = sessions.take(3).toList();

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md + 4,
              vertical: AppSpacing.xs,
            ),
            leading: Text(
              latestMood?.emotion.emoji ?? '🙂',
              style: const TextStyle(fontSize: 30),
            ),
            title: Text(
              latestMood == null
                  ? context.strings.noMoodYet
                  : context.strings.lastMood(
                      latestMood.emotion.label(context.strings),
                    ),
              style: text.titleMedium,
            ),
            subtitle: Text(
              latestMood == null
                  ? context.strings.noMoodHint
                  : '${context.strings.day(latestMood.at)} ${TimeFormat.hourMinute(latestMood.at)}',
            ),
          ),
          if (recent.isNotEmpty) const Divider(),
          for (final s in recent)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md + 4,
              ),
              leading: Text(
                s.activity.emoji,
                style: const TextStyle(fontSize: 24),
              ),
              title: Text(s.activity.label(context.strings)),
              subtitle: Text(
                '${context.strings.day(s.startedAt)} ${TimeFormat.hourMinute(s.startedAt)}'
                ' · ${context.strings.duration(s.duration)}',
              ),
              trailing: s.correct + s.wrong == 0
                  ? null
                  : Text(
                      context.strings.correctOf(s.correct, s.correct + s.wrong),
                    ),
            ),
          if (recent.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: TextButton(
                onPressed: () => context.push(Routes.childReports(child.id)),
                child: Text(context.strings.seeFullReport),
              ),
            ),
        ],
      ),
    );
  }
}
