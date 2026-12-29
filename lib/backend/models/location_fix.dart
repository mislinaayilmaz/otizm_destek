/// Bir konum ölçümü.
class LocationFix {
  const LocationFix({
    required this.latitude,
    required this.longitude,
    required this.at,
    this.accuracyM,
  });

  final double latitude;
  final double longitude;

  /// Ölçümün yapıldığı an.
  final DateTime at;

  /// Ölçümün kesinliği (metre); bilinmiyorsa `null`.
  final double? accuracyM;

  /// Ölçüm en fazla [maxAge] kadar eski mi?
  bool isNewerThan(Duration maxAge, {DateTime? now}) =>
      (now ?? DateTime.now()).difference(at) <= maxAge;
}
