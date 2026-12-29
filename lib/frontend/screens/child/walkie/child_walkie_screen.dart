import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/live_walkie.dart';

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
          final (emoji, title, message) = _describe(state);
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
                  labels: const WalkieLabels(
                    waiting: 'Ailen gelince konuşabilirsin',
                    peerTalking: 'Ailen konuşuyor, dinle',
                    talking: 'Seni duyuyorlar',
                    joining: 'Telsiz açılıyor',
                    connecting: 'Bağlanıyor',
                    unavailable: 'Şu an konuşulamıyor',
                    noMicrophone: 'Mikrofon kapalı. Ailenden yardım iste.',
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  (String, String, String) _describe(WalkieState state) {
    if (state.talking) {
      return ('🗣️', 'Ailen seni duyuyor', 'Bitince düğmeyi bırak.');
    }
    if (state.peerTalking) {
      return ('👂', 'Ailen konuşuyor', 'Sessizce dinle.');
    }
    return switch (state.status) {
      WalkieStatus.connected => (
        '📻',
        'Ailen burada!',
        'Düğmeye basılı tut, konuş, sonra bırak.',
      ),
      WalkieStatus.waitingForPeer => (
        '📻',
        'Ailen birazdan gelir',
        'Ailen telsizi açınca burada konuşabilirsiniz.',
      ),
      WalkieStatus.unavailable => (
        '📻',
        'Telsiz şu an çalışmıyor',
        'Ailenden yardım isteyebilirsin.',
      ),
      _ => ('📻', 'Bağlanıyor', 'Biraz bekle.'),
    };
  }
}
