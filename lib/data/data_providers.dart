import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/models.dart';
import 'repositories/repository_providers.dart';

// Ekranların izlediği canlı veri akışları.
// Hem ebeveyn hem çocuk tarafı aynı sağlayıcıları kullanır; parametre çocuk kimliğidir.

final childProvider = StreamProvider.family<ChildProfile?, String>(
  (ref, childId) => ref.watch(childRepositoryProvider).watchChild(childId),
);

final childStatusProvider = StreamProvider.family<ChildStatus, String>(
  (ref, childId) => ref.watch(childRepositoryProvider).watchStatus(childId),
);

final scheduleProvider = StreamProvider.family<List<ScheduleItem>, String>(
  (ref, childId) =>
      ref.watch(scheduleRepositoryProvider).watchSchedule(childId),
);

final sessionsProvider = StreamProvider.family<List<ActivitySession>, String>(
  (ref, childId) =>
      ref.watch(activityRepositoryProvider).watchSessions(childId),
);

final emotionsProvider = StreamProvider.family<List<EmotionEntry>, String>(
  (ref, childId) =>
      ref.watch(activityRepositoryProvider).watchEmotions(childId),
);
