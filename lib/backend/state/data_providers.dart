import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';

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

/// Ebeveyn "Sesler"i açık bıraktı mı?
final soundEnabledProvider = Provider<bool>(
  (ref) => ref.watch(currentChildProvider).value?.settings.soundEnabled ?? true,
);

/// Bulut'un ve yönergelerin sesi; "Sesler" kapalıysa susar.
final guideSpeechProvider = Provider<SpeechService>(
  (ref) => ref.watch(soundEnabledProvider)
      ? ref.watch(speechServiceProvider)
      : const SilentSpeechService(),
);

// --- Çocuk kimliğine göre (ebeveyn ve çocuk tarafı ortak) ---

final childProvider = StreamProvider.family<ChildProfile?, String>(
  (ref, childId) => ref.watch(childRepositoryProvider).watchChild(childId),
);

/// Ebeveyn: çocuğa bağlı ve onay bekleyen telefonlar.
final childDevicesProvider = StreamProvider.family<List<ChildDevice>, String>(
  (ref, childId) => ref.watch(childRepositoryProvider).watchDevices(childId),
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

// --- Ebeveyn arayüzünde seçili çocuk ---

/// Ebeveynin şu an baktığı çocuk; seçim yapılmadıysa ilk çocuk.
class SelectedChildController extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String childId) => state = childId;
}

final selectedChildIdProvider =
    NotifierProvider<SelectedChildController, String?>(
      SelectedChildController.new,
    );

final selectedChildProvider = Provider<ChildProfile?>((ref) {
  final children = ref.watch(myChildrenProvider).value ?? const [];
  if (children.isEmpty) return null;
  final selectedId = ref.watch(selectedChildIdProvider);
  return children.firstWhere(
    (c) => c.id == selectedId,
    orElse: () => children.first,
  );
});

// --- Telsiz ve acil yardım ---

final voiceMessagesProvider = StreamProvider.family<List<VoiceMessage>, String>(
  (ref, childId) =>
      ref.watch(communicationRepositoryProvider).watchVoiceMessages(childId),
);

final walkiePresenceProvider = StreamProvider.family<WalkiePresence, String>(
  (ref, childId) => ref.watch(walkieServiceProvider).watchPresence(childId),
);

final openAlertsProvider = StreamProvider.family<List<EmergencyAlert>, String>(
  (ref, childId) =>
      ref.watch(communicationRepositoryProvider).watchOpenAlerts(childId),
);

final alertProvider =
    StreamProvider.family<EmergencyAlert?, ({String childId, String alertId})>(
      (ref, key) => ref
          .watch(communicationRepositoryProvider)
          .watchAlert(key.childId, key.alertId),
    );
