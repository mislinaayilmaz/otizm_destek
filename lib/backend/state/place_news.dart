import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/models.dart';

import 'data_providers.dart';

/// Ebeveyn "hareket edince haber ver"i açık mı bıraktı? Yalnızca bu telefon
/// için geçerlidir.
class MovementNotice extends Notifier<bool> {
  @override
  bool build() => ref.watch(localStorageProvider).movementNotice;

  Future<void> set(bool enabled) async {
    state = enabled;
    await ref.read(localStorageProvider).setMovementNotice(enabled);
  }
}

final movementNoticeProvider = NotifierProvider<MovementNotice, bool>(
  MovementNotice.new,
);

/// Ebeveyn bu olayı duymak istedi mi? Yer silindiyse artık istemiyordur.
bool isWantedNews(
  PlaceEvent event,
  List<SavedPlace> places, {
  required bool movementNotice,
}) {
  if (event.kind == PlaceEventKind.moved) return movementNotice;
  final place = places.where((place) => place.id == event.placeId).firstOrNull;
  if (place == null) return false;
  return event.kind == PlaceEventKind.left
      ? place.notifyExit
      : place.notifyEnter;
}

/// Ebeveynin gördüğü son olayın zamanı (çocuk kimliğine göre).
class PlaceNewsSeen extends Notifier<DateTime> {
  PlaceNewsSeen(this._childId);

  final String _childId;

  @override
  DateTime build() =>
      ref.watch(localStorageProvider).placeNewsSeenAt(_childId) ??
      DateTime.now().subtract(const Duration(days: 1));

  Future<void> markSeen(DateTime until) async {
    if (!until.isAfter(state)) return;
    state = until;
    await ref.read(localStorageProvider).setPlaceNewsSeenAt(_childId, until);
  }
}

final placeNewsSeenProvider =
    NotifierProvider.family<PlaceNewsSeen, DateTime, String>(PlaceNewsSeen.new);

/// Ebeveyn uygulamaya bakmıyorken olanlar, yeniden eskiye ("Siz yokken").
final awayNewsProvider = Provider.family<List<PlaceEvent>, String>((
  ref,
  childId,
) {
  final events =
      ref.watch(childStatusProvider(childId)).value?.placeEvents ?? const [];
  final places = ref.watch(childProvider(childId)).value?.places ?? const [];
  final seenAt = ref.watch(placeNewsSeenProvider(childId));
  final movementNotice = ref.watch(movementNoticeProvider);
  return [
    for (final event in events.reversed)
      if (event.at.isAfter(seenAt) &&
          isWantedNews(event, places, movementNotice: movementNotice))
        event,
  ];
});
