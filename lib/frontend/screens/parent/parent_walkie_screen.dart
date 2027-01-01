import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/config/app_config.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/live_walkie.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

import 'widgets/parent_tab_header.dart';

/// Ebeveyn telsizi: seçili çocukla canlı bas-konuş.
///
/// Bu ekran açıkken ebeveyn kanaldadır; çocuk da kendi telsiz ekranını
/// açınca ses anında iki yöne akar (sırayla, gerçek telsiz gibi).
class ParentWalkieScreen extends ConsumerWidget {
  const ParentWalkieScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = ref.watch(selectedChildProvider);

    if (child == null) {
      return SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.lg,
                0,
              ),
              child: ParentTabHeader(context.strings.walkie),
            ),
            Expanded(
              child: EmptyState(
                emoji: '📻',
                message: context.strings.addChildFirst,
              ),
            ),
          ],
        ),
      );
    }

    return LiveWalkie(
      key: ValueKey(child.id),
      childId: child.id,
      role: WalkieRole.parent,
      builder: (context, state, link) => _ParentWalkieView(
        child: child,
        state: state,
        talkButton: LiveTalkButton(
          link: link,
          state: state,
          size: 92,
          color: AppColors.primary,
          activeColor: const Color(0xFFD9488F),
          labelStyle: Theme.of(context).textTheme.bodyLarge,
          labels: WalkieLabels(
            idle: context.strings.holdToTalk,
            joining: context.strings.walkieOpeningNow,
            connecting: context.strings.connectingNow,
            unavailable: context.strings.connectionNone,
            waiting: context.strings.walkieParentWaiting(child.name),
            peerTalking: context.strings.walkiePeerTalkingNow(child.name),
            talking: context.strings.walkieParentTalking,
            noMicrophone: context.strings.walkieParentNoMic,
          ),
        ),
      ),
    );
  }
}

class _ParentWalkieView extends StatelessWidget {
  const _ParentWalkieView({
    required this.child,
    required this.state,
    required this.talkButton,
  });

  final ChildProfile child;
  final WalkieState state;
  final Widget talkButton;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (title, detail) = _describe(context.strings);

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: ParentTabHeader(
              context.strings.walkie,
              subtitle: child.name,
              trailing: _ChannelPill(state),
            ),
          ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: AppSpacing.page,
                child: Column(
                  children: [
                    AvatarBadge(child.avatar, size: 96),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      title,
                      style: text.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      detail,
                      style: text.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    if (!AppConfig.usesFirebase) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        context.strings.walkieDemo,
                        style: text.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              top: AppSpacing.sm,
              bottom: AppSpacing.md,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: talkButton,
          ),
        ],
      ),
    );
  }

  (String, String) _describe(AppStrings strings) {
    final name = child.name;
    if (state.talking) {
      return (strings.walkieHearsYou, strings.walkieHearsYouHint(name));
    }
    if (state.peerTalking) {
      return (strings.walkiePeerTalks(name), strings.walkiePeerTalksHint);
    }
    return switch (state.status) {
      WalkieStatus.joining || WalkieStatus.connecting => (
        strings.connectingNow,
        strings.walkieConnectingHint,
      ),
      WalkieStatus.waitingForPeer => (
        strings.walkieNotYet(name),
        strings.walkieNotYetHint(name),
      ),
      WalkieStatus.connected => (
        strings.walkieChannelOpen,
        strings.walkieChannelHint(name),
      ),
      WalkieStatus.unavailable => (
        strings.walkieFailed,
        strings.walkieFailedHint,
      ),
    };
  }
}

class _ChannelPill extends StatelessWidget {
  const _ChannelPill(this.state);

  final WalkieState state;

  @override
  Widget build(BuildContext context) {
    final connected = state.status == WalkieStatus.connected;
    return StatusPill(
      label: switch (state.status) {
        WalkieStatus.connected => context.strings.statusConnected,
        WalkieStatus.waitingForPeer => context.strings.statusWaiting,
        WalkieStatus.unavailable => context.strings.statusFailed,
        _ => context.strings.connecting,
      },
      color: connected ? AppColors.success : AppColors.textSecondary,
      background: connected ? AppColors.successSoft : AppColors.surfaceMuted,
    );
  }
}
