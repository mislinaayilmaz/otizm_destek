import 'package:otizm_destek/backend/models/models.dart';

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
  final statusAt = status?.locationUpdatedAt;
  final fromStatus = status != null && status.hasLocation && statusAt != null
      ? (latitude: status.latitude!, longitude: status.longitude!, at: statusAt)
      : null;
  if (fromAlert == null) return fromStatus;
  if (fromStatus == null) return fromAlert;
  return fromStatus.at.isAfter(fromAlert.at) ? fromStatus : fromAlert;
}
