import 'package:url_launcher/url_launcher.dart';

import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/models/map_route.dart';

/// Sesli yol tarifi için Apple Haritalar'ı açar.
Future<void> openVoiceDirections(GeoPoint to, TravelMode mode) => launchUrl(
  Uri.https('maps.apple.com', '/', {
    'daddr': '${to.lat},${to.lng}',
    'dirflg': mode == TravelMode.walk ? 'w' : 'd',
  }),
  mode: LaunchMode.externalApplication,
);
