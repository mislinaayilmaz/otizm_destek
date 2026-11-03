import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/voice_audio_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/walkie.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'widgets/child_status_line.dart';

/// Ebeveyn telsizi: seçili çocukla bas-konuş sesli mesajlaşma.
class ParentWalkieScreen extends ConsumerStatefulWidget {
  const ParentWalkieScreen({super.key});

  @override
  ConsumerState<ParentWalkieScreen> createState() => _ParentWalkieScreenState();
}

class _ParentWalkieScreenState extends ConsumerState<ParentWalkieScreen> {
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
    if (message.from == MessageSender.child && !message.heard) {
      await ref
          .read(communicationRepositoryProvider)
          .markHeard(message.childId, message.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final child = ref.watch(selectedChildProvider);

    if (child == null) {
      return const SafeArea(
        child: EmptyState(emoji: '📻', message: 'Önce bir çocuk ekleyin.'),
      );
    }
    final messages = ref.watch(voiceMessagesProvider(child.id));

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                AvatarBadge(child.avatar, size: 48),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Telsiz', style: text.headlineSmall),
                      Text(child.name, style: text.bodyMedium),
                    ],
                  ),
                ),
                ChildPresencePill(childId: child.id),
              ],
            ),
          ),
          Expanded(
            child: AsyncValueView(
              value: messages,
              data: (list) => list.isEmpty
                  ? EmptyState(
                      emoji: '📻',
                      message: 'Henüz mesaj yok',
                      detail:
                          'Aşağıdaki düğmeye basılı tutup konuşun; ${child.name} '
                          'kendi telefonunda dinleyebilir.',
                    )
                  : ListView(
                      reverse: true,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.sm,
                      ),
                      children: [
                        for (final m in list.reversed)
                          VoiceMessageBubble(
                            message: m,
                            mine: m.from == MessageSender.parent,
                            senderName: m.from == MessageSender.parent
                                ? 'Siz'
                                : child.name,
                            playing: _playingId == m.id,
                            bubbleColor: m.from == MessageSender.parent
                                ? AppColors.primarySoft
                                : AppColors.surface,
                            accentColor: AppColors.primary,
                            onPlay: () => _play(m),
                          ),
                      ],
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
            child: PushToTalkButton(
              size: 84,
              color: AppColors.primary,
              activeColor: const Color(0xFFD9488F),
              labelStyle: text.bodyMedium,
              onRecorded: (clip) => ref
                  .read(communicationRepositoryProvider)
                  .sendVoiceMessage(
                    child.id,
                    from: MessageSender.parent,
                    audio: clip.bytes,
                    durationMs: clip.durationMs,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
