/// Canlı telsiz: iki cihaz aynı anda telsiz ekranındayken ses anlık iletilir.
///
/// Bir taraf düğmeye basılı tuttuğu sürece mikrofonu açıktır; diğer taraf
/// hoparlörden duyar. Aynı anda yalnızca bir kişi konuşur (gerçek telsiz gibi).
enum WalkieRole { parent, child }

enum WalkieStatus {
  /// Mikrofon ve bağlantı hazırlanıyor.
  joining,

  /// Bu taraf kanalda; diğer taraf telsiz ekranını açmamış.
  waitingForPeer,

  /// İki taraf da kanalda, ses bağlantısı kuruluyor.
  connecting,

  /// Konuşmaya hazır.
  connected,

  /// Ses bağlantısı uzun süredir kurulamadı; arka planda deneme sürer.
  unavailable,
}

/// Neden konuşulamadı; arayüz buna göre kısa bir açıklama gösterir.
enum TalkRefusal { notConnected, peerTalking, noMicrophone }

class WalkieState {
  const WalkieState({
    this.status = WalkieStatus.joining,
    this.talking = false,
    this.peerTalking = false,
    this.microphoneAllowed = true,
  });

  final WalkieStatus status;

  /// Bu taraf şu an konuşuyor (mikrofon açık).
  final bool talking;

  /// Diğer taraf şu an konuşuyor.
  final bool peerTalking;

  /// Mikrofon izni verilmediyse yalnızca dinlenebilir.
  final bool microphoneAllowed;

  bool get canTalk =>
      status == WalkieStatus.connected && microphoneAllowed && !peerTalking;

  WalkieState copyWith({
    WalkieStatus? status,
    bool? talking,
    bool? peerTalking,
    bool? microphoneAllowed,
  }) => WalkieState(
    status: status ?? this.status,
    talking: talking ?? this.talking,
    peerTalking: peerTalking ?? this.peerTalking,
    microphoneAllowed: microphoneAllowed ?? this.microphoneAllowed,
  );
}

/// Kim telsiz ekranında: diğer ekranlarda "telsizde" şeridi için.
class WalkiePresence {
  const WalkiePresence({this.parentHereAt, this.childHereAt});

  /// Taraflar burada olduklarını düzenli olarak yeniler; bu süreden eski
  /// işaret, uygulaması kapanmış (ayrıldığını yazamamış) bir cihazdır.
  static const freshFor = Duration(seconds: 45);
  static const heartbeat = Duration(seconds: 20);

  final DateTime? parentHereAt;
  final DateTime? childHereAt;

  bool isHere(WalkieRole role, {DateTime? now}) {
    final at = role == WalkieRole.parent ? parentHereAt : childHereAt;
    if (at == null) return false;
    return (now ?? DateTime.now()).difference(at) < freshFor;
  }
}
