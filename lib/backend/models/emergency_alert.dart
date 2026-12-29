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

  factory EmergencyAlert.fromMap(
    String id,
    String childId,
    Map<String, dynamic> map, {
    bool sent = true,
  }) {
    return EmergencyAlert(
      id: id,
      childId: childId,
      status: AlertStatus.values.byName(map['status'] as String),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      sent: sent,
    );
  }
}
