import 'package:otizm_destek/l10n/app_strings.dart';

/// "300 m", "4,3 km" (İngilizcede "4.3 km").
String distanceText(AppStrings strings, num meters) {
  if (meters < 1000) {
    final rounded = meters < 100 ? meters.round() : (meters / 10).round() * 10;
    return '$rounded m';
  }
  final km = (meters / 1000).toStringAsFixed(meters < 10000 ? 1 : 0);
  final turkish = strings.localeName == 'tr';
  return '${turkish ? km.replaceFirst('.', ',') : km} km';
}
