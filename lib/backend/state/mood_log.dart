import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/emotion.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

import 'pairing_controller.dart';

/// Çocuğun seçtiği veya söylediği duyguyu ebeveyn raporuna ekler.
class MoodLog {
  const MoodLog(this._ref);

  final Ref _ref;

  Future<void> add(Emotion mood) async {
    final childId = _ref.read(pairedChildIdProvider);
    if (childId == null) return;
    await _ref
        .read(activityRepositoryProvider)
        .logEmotion(
          EmotionEntry(
            id: IdGenerator.id('emotion'),
            childId: childId,
            emotion: mood,
            at: DateTime.now(),
          ),
        );
  }
}

final moodLogProvider = Provider<MoodLog>(MoodLog.new);
