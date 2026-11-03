import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/services/speech_service.dart';
import '../../../../core/utils/id_generator.dart';
import '../../../../data/models/models.dart';
import '../../../../data/repositories/repository_providers.dart';
import '../../../../shared/widgets/big_card_button.dart';
import '../../../pairing/controllers/pairing_controller.dart';
import '../../widgets/child_page.dart';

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
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Text(
            'Bugün nasıl hissediyorsun?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              padding: const EdgeInsets.only(bottom: 88),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(emotion.emoji, style: const TextStyle(fontSize: 120)),
            const SizedBox(height: 16),
            Text(
              'Sen şimdi ${emotion.label.toLowerCase()} hissediyorsun.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 32),
            if (emotion.needsSupport) ...[
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.calmTeal,
                  foregroundColor: AppColors.childText,
                  minimumSize: const Size.fromHeight(72),
                ),
                onPressed: () =>
                    context.go(Routes.childActivity(ActivityType.calm)),
                child: const Text('🫧  Sakinleşelim mi?'),
              ),
              const SizedBox(height: 16),
            ],
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(64),
              ),
              onPressed: () => setState(() => _selected = null),
              child: const Text('Tamam', style: TextStyle(fontSize: 22)),
            ),
          ],
        ),
      ),
    );
  }
}
