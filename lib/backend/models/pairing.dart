/// Ebeveynin çocuğun telefonuna girdiği kısa süreli, tek kullanımlık kod.
class PairingCode {
  const PairingCode(this.code, this.expiresAt);

  /// Bu süre `firebase/firestore.rules` içindeki `isFresh` ile aynı olmalı.
  static const lifetime = Duration(minutes: 10);

  final String code;
  final DateTime expiresAt;
}

/// Çocuğun telefonunun gönderdiği, ebeveynin onayını bekleyen istek.
class PairingRequest {
  const PairingRequest({required this.childId, required this.checkNumber});

  final String childId;

  /// İki telefonda da görünen iki haneli sayı. Ebeveyn aynı olduğunu görünce
  /// onaylar; kodu tahmin eden bir yabancının telefonu böyle ayırt edilir.
  final String checkNumber;
}

/// Çocuğun telefonunun eşleşme durumu.
enum PairingState {
  waiting,
  approved,

  /// Ebeveyn reddetti veya telefonu sonradan kaldırdı.
  removed,
}

/// Bir çocuğa bağlı olan ya da onay bekleyen telefon.
class ChildDevice {
  const ChildDevice({
    required this.id,
    required this.approved,
    required this.pairedAt,
    this.checkNumber,
  });

  final String id;
  final bool approved;
  final DateTime pairedAt;
  final String? checkNumber;

  ChildDevice approve() => ChildDevice(
    id: id,
    approved: true,
    pairedAt: pairedAt,
    checkNumber: checkNumber,
  );
}
