import 'package:flutter/widgets.dart';

import 'package:otizm_destek/backend/models/place_event.dart';

import 'package:otizm_destek/frontend/utils/distance_text.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// "Ev bölgesinden çıktı", "Okul bölgesine girdi", "180 m yer değiştirdi"
String placeEventText(BuildContext context, PlaceEvent event) {
  final strings = context.strings;
  final place = event.placeName ?? '';
  return switch (event.kind) {
    PlaceEventKind.left => strings.eventLeft(place),
    PlaceEventKind.entered => strings.eventEntered(place),
    PlaceEventKind.moved => strings.eventMoved(
      distanceText(context, event.distanceM ?? 0),
    ),
  };
}
