/// Alanlara ne yazılabilir? Ekranlar bu kuralları
/// `frontend/widgets/typing.dart` üzerinden kullanır.
abstract final class TypingRules {
  static const nameMax = 40;
  static const titleMax = 60;
  static const emailMax = 254;
  static const passwordMax = 128;

  /// Kişi adı: harf, boşluk, kesme, nokta ve tire.
  static final notInName = RegExp(
    r"[^\p{L}\u0300-\u036F '’.\-]",
    unicode: true,
  );

  /// Başlık, yer adı, ilgi alanı: rakam ve noktalama da olur, emoji olmaz.
  static final notInTitle = RegExp(
    r"[^\p{L}\u0300-\u036F\p{Nd} '’.,:;!?()/&+\-]",
    unicode: true,
  );

  /// E-posta: boşluksuz, Türkçe harfsiz.
  static final notInEmail = RegExp(r'[^\x21-\x7E]');

  /// "E-posta veya telefon": numara boşlukla da yazılabilir.
  static final notInAccount = RegExp(r'[^\x20-\x7E]');

  /// Cep telefonunu yazıldıkça biçimler: "05551234567", "555 123 45 67" ve
  /// "+90 555 123 45 67" → "0555 123 45 67". 05 ile başlamayan yazılmaz.
  static String phone(String typed) {
    var digits = typed.replaceAll(RegExp('[^0-9]'), '');
    if (digits.startsWith('90')) digits = digits.substring(1);
    final hasZero = digits.startsWith('0');
    final rest = hasZero ? digits.substring(1) : digits;
    if (!rest.startsWith('5')) return hasZero ? '0' : '';
    final d = '0$rest';
    String part(int from, int to) =>
        d.length <= from ? '' : d.substring(from, to.clamp(from, d.length));
    return [
      part(0, 4),
      part(4, 7),
      part(7, 9),
      part(9, 11),
    ].where((group) => group.isNotEmpty).join(' ');
  }
}
