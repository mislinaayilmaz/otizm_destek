import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/live_walkie.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

/// Çocuğun telsizi: tek büyük bas-konuş düğmesi, ailesiyle canlı konuşma.
class ChildWalkieScreen extends ConsumerWidget {
  const ChildWalkieScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final childId = ref.watch(pairedChildIdProvider)!;

    return ChildPage.activity(
      ActivityType.walkie,
      body: LiveWalkie(
        childId: childId,
        role: WalkieRole.child,
        builder: (context, state, link) {
          final (emoji, title, message) = _describe(context.strings, state);
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              ChildUi.dockClearance,
            ),
            child: Column(
              children: [
                Expanded(
                  child: ChildMessage(
                    emoji: emoji,
                    title: title,
                    message: message,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                LiveTalkButton(
                  link: link,
                  state: state,
                  size: 116,
                  color: const Color(0xFFE38FA6),
                  activeColor: AppColors.childSuccess,
                  labelStyle: Theme.of(context).textTheme.titleLarge,
                  labels: WalkieLabels(
                    idle: context.strings.holdToTalk,
                    waiting: context.strings.walkieChildWaiting,
                    peerTalking: context.strings.walkieChildPeer,
                    talking: context.strings.walkieChildHeard,
                    joining: context.strings.walkieOpening,
                    connecting: context.strings.connecting,
                    unavailable: context.strings.walkieChildUnavailable,
                    noMicrophone: context.strings.walkieChildNoMic,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  (String, String, String) _describe(AppStrings strings, WalkieState state) {
    if (state.talking) {
      return ('🗣️', strings.walkieFamilyHears, strings.walkieReleaseHint);
    }
    if (state.peerTalking) {
      return ('👂', strings.walkieFamilyTalks, strings.walkieListenHint);
    }
    return switch (state.status) {
      WalkieStatus.connected => (
        '📻',
        strings.walkieFamilyHere,
        strings.walkieHoldHint,
      ),
      WalkieStatus.waitingForPeer => (
        '📻',
        strings.walkieFamilySoon,
        strings.walkieFamilySoonHint,
      ),
      WalkieStatus.unavailable => (
        '📻',
        strings.walkieNotWorking,
        strings.askFamily,
      ),
      _ => ('📻', strings.connecting, strings.waitABit),
    };
  }
}
