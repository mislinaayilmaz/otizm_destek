import 'package:otizm_destek/backend/models/models.dart';

/// Çocuk cihazının gönderdiği son konum; hiç gelmediyse `null`.
({double latitude, double longitude, DateTime at})? lastLocation(
  ChildStatus? status,
) {
  final at = status?.locationUpdatedAt;
  return status == null || !status.hasLocation || at == null
      ? null
      : (latitude: status.latitude!, longitude: status.longitude!, at: at);
}

/// Yardım çağrısında gösterilecek konum: çağrıya eklenen konum ile çocuk
/// cihazının sonradan gönderdiği anlık konumdan daha yeni olanı.
///
/// Çağrı konum ölçümünü beklemeden gider; taze ölçüm birkaç saniye sonra
/// anlık duruma yazılır.
({double latitude, double longitude, DateTime at})? alertLocation(
  EmergencyAlert alert,
  ChildStatus? status,
) {
  final fromAlert = alert.hasLocation
      ? (
          latitude: alert.latitude!,
          longitude: alert.longitude!,
          at: alert.createdAt,
        )
      : null;
  final fromStatus = lastLocation(status);
  if (fromAlert == null) return fromStatus;
  if (fromStatus == null) return fromAlert;
  return fromStatus.at.isAfter(fromAlert.at) ? fromStatus : fromAlert;
}
