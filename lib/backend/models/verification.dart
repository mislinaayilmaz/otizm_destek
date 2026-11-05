/// Doğrulama kodunun gönderildiği kanal.
enum CodeChannel { email, phone }

/// Kodun kullanıcıya nasıl ulaştığı.
enum CodeDelivery {
  /// 6 haneli kod (SMS veya demo e-postası).
  sixDigitCode,

  /// İçinde tek kullanımlık güvenlik kodu olan e-posta bağlantısı
  /// (Firebase şifre sıfırlama e-postası).
  emailLink,
}

/// Gönderilmiş bir doğrulama kodunun oturumu.
///
/// Kodun kendisi burada tutulmaz; yalnızca doğrulama için gereken kimlik.
class CodeChallenge {
  const CodeChallenge({
    required this.id,
    required this.channel,
    required this.delivery,
    required this.maskedDestination,
    required this.resendAvailableAt,
  });

  /// Doğrulama oturumu (mock: kod kaydı, Firebase: verificationId).
  final String id;
  final CodeChannel channel;
  final CodeDelivery delivery;

  /// "m***z@gmail.com", "+90 5•• ••• •• 01" gibi; tam adres ekranda yazmaz.
  final String maskedDestination;

  /// Bu zamandan önce yeniden kod istenemez.
  final DateTime resendAvailableAt;
}
