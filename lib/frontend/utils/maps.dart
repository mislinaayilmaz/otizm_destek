import 'package:url_launcher/url_launcher.dart';

/// Apple Haritalar'da bir konumu açar (API anahtarı gerektirmez).
Future<void> openInMaps(double latitude, double longitude, String label) =>
    launchUrl(
      Uri.https('maps.apple.com', '/', {
        'll': '$latitude,$longitude',
        'q': label,
      }),
      mode: LaunchMode.externalApplication,
    );

/// Apple Haritalar'da bulunduğunuz yerden bir konuma yol tarifi açar.
Future<void> openDirections(double latitude, double longitude) => launchUrl(
  Uri.https('maps.apple.com', '/', {'daddr': '$latitude,$longitude'}),
  mode: LaunchMode.externalApplication,
);
