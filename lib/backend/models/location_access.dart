/// Çocuk cihazının konum izni.
enum LocationAccess {
  /// iPhone henüz sormadı.
  notAsked,

  /// Reddedildi; yalnızca iPhone Ayarları'ndan açılabilir.
  denied,

  /// Uygulama açıkken.
  whileInUse,

  /// Her zaman (ekran kilitliyken de).
  always,

  /// Cihazda Konum Servisleri tamamen kapalı.
  servicesOff;

  bool get granted => this == whileInUse || this == always;

  static LocationAccess? tryParse(String? name) =>
      name == null ? null : values.asNameMap()[name];
}
