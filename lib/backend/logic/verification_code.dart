import 'package:otizm_destek/l10n/app_strings.dart';

import 'dart:math';

/// Doğrulama kodu kuralları (şifre sıfırlama, telefon doğrulama).
abstract final class VerificationCodePolicy {
  static const codeLength = 6;

  /// Kod bu süre sonunda geçersiz olur.
  static const timeToLive = Duration(minutes: 10);

  /// Bu kadar yanlış denemeden sonra kod kilitlenir; yeni kod istenmelidir.
  static const maxAttempts = 5;

  /// Aynı adrese yeni kod istemek için bekleme süresi.
  static const resendCooldown = Duration(seconds: 60);
}

enum CodeCheck { ok, wrong, expired, locked, unknown }

class _IssuedCode {
  _IssuedCode(this.destination, this.code, this.issuedAt);

  final String destination;
  final String code;
  final DateTime issuedAt;
  int attempts = 0;
  bool used = false;
}

/// Kod üretir ve doğrular (demo/mock katmanı). Firebase'de bu iş Firebase'in
/// kendi sunucularında yapılır; kurallar aynıdır.
class VerificationCodeIssuer {
  VerificationCodeIssuer({Random? random, DateTime Function()? clock})
    : _random = random ?? Random.secure(),
      _clock = clock ?? DateTime.now;

  final Random _random;
  final DateTime Function() _clock;
  final _codes = <String, _IssuedCode>{};
  final _lastSentTo = <String, DateTime>{};
  int _counter = 0;

  /// Yeni bir kod üretir; bekleme süresi dolmadıysa `null`.
  ({String id, String code})? issue(String destination) {
    final now = _clock();
    final last = _lastSentTo[destination];
    if (last != null &&
        now.difference(last) < VerificationCodePolicy.resendCooldown) {
      return null;
    }
    final code = List.generate(
      VerificationCodePolicy.codeLength,
      (_) => _random.nextInt(10),
    ).join();
    final id = 'code_${++_counter}_${now.microsecondsSinceEpoch}';
    _codes[id] = _IssuedCode(destination, code, now);
    _lastSentTo[destination] = now;
    return (id: id, code: code);
  }

  DateTime resendAvailableAt(String destination) =>
      (_lastSentTo[destination] ?? _clock()).add(
        VerificationCodePolicy.resendCooldown,
      );

  /// Kodu doğrular; doğruysa kod bir daha kullanılamaz.
  CodeCheck check(String id, String code) {
    final issued = _codes[id];
    if (issued == null || issued.used) return CodeCheck.unknown;
    if (_clock().difference(issued.issuedAt) >
        VerificationCodePolicy.timeToLive) {
      return CodeCheck.expired;
    }
    if (issued.attempts >= VerificationCodePolicy.maxAttempts) {
      return CodeCheck.locked;
    }
    issued.attempts++;
    if (issued.code != code.trim()) {
      return issued.attempts >= VerificationCodePolicy.maxAttempts
          ? CodeCheck.locked
          : CodeCheck.wrong;
    }
    issued.used = true;
    return CodeCheck.ok;
  }

  /// Doğrulanmış kodun ait olduğu adres.
  String? destinationOf(String id) => _codes[id]?.destination;
}

/// Kod denetim sonucunun kullanıcıya gösterilecek açıklaması.
String codeCheckMessage(CodeCheck check, AppStrings strings) => switch (check) {
  CodeCheck.ok => '',
  CodeCheck.wrong => strings.codeWrong,
  CodeCheck.expired => strings.codeExpired,
  CodeCheck.locked => strings.codeLocked,
  CodeCheck.unknown => strings.codeInvalid,
};
