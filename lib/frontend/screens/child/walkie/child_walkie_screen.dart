import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/voice_audio_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/walkie.dart';

/// Çocuğun telsizi: tek büyük bas-konuş düğmesi ve ailesinden gelen mesajlar.
class ChildWalkieScreen extends ConsumerStatefulWidget {
  const ChildWalkieScreen({super.key});

  @override
  ConsumerState<ChildWalkieScreen> createState() => _ChildWalkieScreenState();
}

class _ChildWalkieScreenState extends ConsumerState<ChildWalkieScreen> {
  String? _playingId;
  StreamSubscription<void>? _completion;

  @override
  void initState() {
    super.initState();
    _completion = ref.read(voicePlayerProvider).onComplete.listen((_) {
      if (mounted) setState(() => _playingId = null);
    });
  }

  @override
  void dispose() {
    _completion?.cancel();
    super.dispose();
  }

  Future<void> _play(VoiceMessage message) async {
    setState(() => _playingId = message.id);
    await ref.read(voicePlayerProvider).play(message.audio);
    if (message.from == MessageSender.parent && !message.heard) {
      await ref
          .read(communicationRepositoryProvider)
          .markHeard(message.childId, message.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final childId = ref.watch(pairedChildIdProvider)!;
    final messages =
        ref.watch(voiceMessagesProvider(childId)).value ?? const [];
    final unheard = messages
        .where((m) => m.from == MessageSender.parent && !m.heard)
        .toList();
    final recent = messages.reversed.take(6).toList();

    return ChildPage.activity(
      ActivityType.walkie,
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          ChildUi.dockClearance,
        ),
        child: Column(
          children: [
            if (unheard.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: ChildButton(
                  label: 'Ailenden mesaj var · Dinle',
                  icon: Icons.play_arrow_rounded,
                  color: AppColors.rose,
                  onPressed: () => _play(unheard.first),
                ),
              ),
            Expanded(
              child: recent.isEmpty
                  ? const ChildMessage(
                      emoji: '📻',
                      title: 'Ailenle konuş',
                      message: 'Düğmeye basılı tut, konuş ve bırak.',
                    )
                  : ListView(
                      reverse: true,
                      children: [
                        for (final m in recent)
                          VoiceMessageBubble(
                            message: m,
                            mine: m.from == MessageSender.child,
                            senderName: m.from == MessageSender.child
                                ? 'Sen'
                                : 'Ailen',
                            playing: _playingId == m.id,
                            bubbleColor: m.from == MessageSender.child
                                ? AppColors.sky
                                : AppColors.childSurface,
                            accentColor: AppColors.childText,
                            onPlay: () => _play(m),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: AppSpacing.md),
            PushToTalkButton(
              size: 116,
              color: const Color(0xFFE38FA6),
              activeColor: AppColors.childSuccess,
              labelStyle: Theme.of(context).textTheme.titleLarge,
              onRecorded: (clip) => ref
                  .read(communicationRepositoryProvider)
                  .sendVoiceMessage(
                    childId,
                    from: MessageSender.child,
                    audio: clip.bytes,
                    durationMs: clip.durationMs,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
