import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// "Bugün nasıl hissediyorsun?" duygu günlüğü.
///
/// TODO(oyun): Yüz ifadesi – duygu eşleştirme oyunu (duygu tanıma çalışması).
class EmotionScreen extends ConsumerStatefulWidget {
  const EmotionScreen({super.key});

  @override
  ConsumerState<EmotionScreen> createState() => _EmotionScreenState();
}

class _EmotionScreenState extends ConsumerState<EmotionScreen> {
  Emotion? _selected;

  Future<void> _select(Emotion emotion) async {
    setState(() => _selected = emotion);
    final childId = ref.read(pairedChildIdProvider)!;
    await ref
        .read(activityRepositoryProvider)
        .logEmotion(
          EmotionEntry(
            id: IdGenerator.id('emotion'),
            childId: childId,
            emotion: emotion,
            at: DateTime.now(),
          ),
        );
    await ref
        .read(speechServiceProvider)
        .speak('Sen şimdi ${emotion.label.toLowerCase()} hissediyorsun.');
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;

    return ChildPage(
      activity: ActivityType.emotions,
      body: selected == null ? _picker() : _result(selected),
    );
  }

  Widget _picker() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          Text(
            'Bugün nasıl hissediyorsun?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              padding: const EdgeInsets.only(
                bottom: ChildUi.calmButtonClearance,
              ),
              children: [
                for (final emotion in Emotion.values)
                  BigCardButton(
                    emoji: emotion.emoji,
                    label: emotion.label,
                    color: AppColors.calmYellow,
                    onTap: () => _select(emotion),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _result(Emotion emotion) {
    return ChildMessage(
      emoji: emotion.emoji,
      title: 'Sen şimdi ${emotion.label.toLowerCase()} hissediyorsun.',
      actions: [
        if (emotion.needsSupport)
          ChildButton(
            label: '🫧  Sakinleşelim mi?',
            color: AppColors.calmTeal,
            onPressed: () =>
                context.go(Routes.childActivity(ActivityType.calm)),
          ),
        ChildButton(
          label: 'Tamam',
          secondary: true,
          onPressed: () => setState(() => _selected = null),
        ),
      ],
    );
  }
}
