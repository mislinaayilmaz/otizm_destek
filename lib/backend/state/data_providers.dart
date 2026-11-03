import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';

import 'auth_controller.dart';
import 'pairing_controller.dart';

// Ekranların izlediği canlı veri akışları.
// Ekranlar repository'leri doğrudan değil, bu sağlayıcılar üzerinden dinler.

// --- Oturuma göre ---

/// Giriş yapmış ebeveynin çocukları (ebeveyn ana sayfası).
final myChildrenProvider = StreamProvider<List<ChildProfile>>((ref) {
  final parent = ref.watch(authControllerProvider);
  if (parent == null) return Stream.value(const []);
  return ref.watch(childRepositoryProvider).watchChildren(parent.id);
});

/// Bu cihazın eşleştiği çocuğun profili, ayarlar dahil (çocuk modu).
final currentChildProvider = StreamProvider<ChildProfile?>((ref) {
  final childId = ref.watch(pairedChildIdProvider);
  if (childId == null) return Stream.value(null);
  return ref.watch(childRepositoryProvider).watchChild(childId);
});

// --- Çocuk kimliğine göre (ebeveyn ve çocuk tarafı ortak) ---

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
