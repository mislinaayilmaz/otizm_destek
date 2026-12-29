import 'package:flutter/widgets.dart';

/// "300 m", "4,3 km" (İngilizcede "4.3 km").
String distanceText(BuildContext context, num meters) {
  if (meters < 1000) {
    final rounded = meters < 100 ? meters.round() : (meters / 10).round() * 10;
    return '$rounded m';
  }
  final km = (meters / 1000).toStringAsFixed(meters < 10000 ? 1 : 0);
  final turkish = Localizations.localeOf(context).languageCode == 'tr';
  return '${turkish ? km.replaceFirst('.', ',') : km} km';
}
