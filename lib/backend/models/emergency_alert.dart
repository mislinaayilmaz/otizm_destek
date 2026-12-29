import 'package:otizm_destek/backend/utils/read_map.dart';

enum AlertStatus {
  /// Çocuk yardım istedi, ebeveyn henüz görmedi.
  active,

  /// Ebeveyn gördü ("Geliyorum"); çocuğun ekranı buna göre değişir.
  acknowledged,

  /// Çocuk "Yanlışlıkla bastım" dedi.
  cancelled,
}

/// Çocuğun "Yardım" düğmesine basmasıyla oluşan acil durum çağrısı.
class EmergencyAlert {
  const EmergencyAlert({
    required this.id,
    required this.childId,
    required this.status,
    required this.createdAt,
    this.latitude,
    this.longitude,
    this.sent = true,
  });

  final String id;
  final String childId;
  final AlertStatus status;
  final DateTime createdAt;

  /// Çağrı anındaki konum (alınabildiyse).
  final double? latitude;
  final double? longitude;

  /// Çağrı bu telefondan çıktı mı? İnternet yokken `false` kalır; bağlantı
  /// gelince çağrı kendiliğinden gider. Yalnızca çocuğun cihazında anlamlıdır,
  /// belgede saklanmaz.
  final bool sent;

  bool get isActive => status == AlertStatus.active;
  bool get hasLocation => latitude != null && longitude != null;

  EmergencyAlert copyWith({AlertStatus? status, bool? sent}) => EmergencyAlert(
    id: id,
    childId: childId,
    status: status ?? this.status,
    createdAt: createdAt,
    latitude: latitude,
    longitude: longitude,
    sent: sent ?? this.sent,
  );

  Map<String, dynamic> toMap() => {
    'status': status.name,
    'createdAt': createdAt.millisecondsSinceEpoch,
    'updatedAt': createdAt.millisecondsSinceEpoch,
    'latitude': latitude,
    'longitude': longitude,
  };

  /// Yardım çağrısı hiçbir zaman atlanmaz: okunamayan durum "bekliyor",
  /// okunamayan zaman "şimdi" sayılır.
  factory EmergencyAlert.fromMap(
    String id,
    String childId,
    Map<String, dynamic> map, {
    bool sent = true,
  }) {
    return EmergencyAlert(
      id: id,
      childId: childId,
      status:
          AlertStatus.values.asNameMap()[map['status']] ?? AlertStatus.active,
      createdAt: map.readTime('createdAt') ?? DateTime.now(),
      latitude: map.readDouble('latitude'),
      longitude: map.readDouble('longitude'),
      sent: sent,
    );
  }
}
