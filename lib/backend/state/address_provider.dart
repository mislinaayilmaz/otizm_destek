import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/services/map_service.dart';

/// Bir noktanın adresi; bulunamazsa `null`.
final addressProvider = FutureProvider.autoDispose.family<String?, GeoPoint>(
  (ref, at) => ref
      .watch(mapServiceProvider)
      .addressOf(at, language: ref.watch(languageProvider).code),
);

/// Çocuk yürürken her adımda yeni adres sorulmasın: yaklaşık 10 metrede bir.
GeoPoint roundedForAddress(GeoPoint at) => (
  lat: double.parse(at.lat.toStringAsFixed(4)),
  lng: double.parse(at.lng.toStringAsFixed(4)),
);
