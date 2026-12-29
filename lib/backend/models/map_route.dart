import 'package:otizm_destek/backend/logic/geo.dart';

enum TravelMode { drive, walk }

/// Haritadaki yol tarifi.
class MapRoute {
  const MapRoute({
    required this.distanceM,
    required this.duration,
    required this.steps,
    required this.points,
  });

  final double distanceM;
  final Duration duration;
  final List<RouteStep> steps;

  /// Haritada çizilecek yol.
  final List<GeoPoint> points;
}

/// "300 m sonra sağa dönün" gibi tek bir adım.
class RouteStep {
  const RouteStep(this.text, this.distanceM);

  final String text;
  final double distanceM;
}

/// Haritada adıyla veya adresiyle bulunan yer.
class FoundPlace {
  const FoundPlace({
    required this.name,
    required this.address,
    required this.at,
  });

  final String name;
  final String address;
  final GeoPoint at;
}
