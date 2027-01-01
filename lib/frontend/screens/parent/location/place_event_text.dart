import 'package:otizm_destek/backend/models/place_event.dart';

import 'package:otizm_destek/frontend/utils/distance_text.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

/// "Ev bölgesinden çıktı", "Okul bölgesine girdi", "180 m yer değiştirdi"
String placeEventText(AppStrings strings, PlaceEvent event) {
  final place = event.placeName ?? '';
  return switch (event.kind) {
    PlaceEventKind.left => strings.eventLeft(place),
    PlaceEventKind.entered => strings.eventEntered(place),
    PlaceEventKind.moved => strings.eventMoved(
      distanceText(strings, event.distanceM ?? 0),
    ),
  };
}
