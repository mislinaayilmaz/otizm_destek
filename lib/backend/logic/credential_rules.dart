import 'package:otizm_destek/backend/models/verification.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

/// E-posta, telefon ve şifre kuralları; kayıt, profil ve şifre sıfırlama ortak kullanır.
abstract final class CredentialRules {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static bool isEmail(String value) => _email.hasMatch(value.trim());

  /// Türkiye cep telefonunu E.164 biçimine çevirir: "0555 123 45 67",
  /// "555 123 4567", "+90 555 123 45 67" → "+905551234567". Geçersizse `null`.
  static String? normalizeTrPhone(String input) {
    var digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('90') && digits.length == 12) {
      digits = digits.substring(2);
    }
    if (digits.startsWith('0') && digits.length == 11) {
      digits = digits.substring(1);
    }
    if (digits.length != 10 || !digits.startsWith('5')) return null;
    return '+90$digits';
  }

  /// "E-posta veya telefon" alanına yazılan hangisi? İkisi de değilse `null`.
  static CodeChannel? channelOf(String input) {
    if (isEmail(input)) return CodeChannel.email;
    // Yarım yazılmış "ali5551234567" telefon sayılmasın.
    final onlyPhoneCharacters = RegExp(r'^[0-9+() -]+$').hasMatch(input.trim());
    return onlyPhoneCharacters && normalizeTrPhone(input) != null
        ? CodeChannel.phone
        : null;
  }

  /// "+905551234567" → "+90 555 123 45 67"
  static String formatTrPhone(String e164) {
    final d = e164.replaceFirst('+90', '');
    if (d.length != 10) return e164;
    return '+90 ${d.substring(0, 3)} ${d.substring(3, 6)} '
        '${d.substring(6, 8)} ${d.substring(8)}';
  }

  /// Ekranda tam adres yazmasın: "+90 5•• ••• •• 67", "m•••z@gmail.com".
  static String mask(String destination) {
    if (destination.startsWith('+90') && destination.length == 13) {
      final d = destination.substring(3);
      return '+90 ${d[0]}•• ••• •• ${d.substring(8)}';
    }
    final at = destination.indexOf('@');
    if (at <= 0) return destination;
    final name = destination.substring(0, at);
    final masked = name.length <= 2
        ? '${name[0]}•'
        : '${name[0]}${'•' * (name.length - 2).clamp(1, 5)}${name[name.length - 1]}';
    return '$masked${destination.substring(at)}';
  }

  /// Şifre uygunsa `null`, değilse ne eksik olduğunu söyleyen mesaj.
  static String? passwordProblem(String password, AppStrings strings) {
    if (password.length < 8) return strings.passwordShort;
    if (!password.contains(RegExp(r'[A-Za-zÇĞİÖŞÜçğıöşü]'))) {
      return strings.passwordNoLetter;
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return strings.passwordNoDigit;
    }
    return null;
  }
}
