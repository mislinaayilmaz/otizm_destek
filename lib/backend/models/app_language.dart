/// Uygulamanın dili.
///
/// Dil seçimi, bütün ekranlar çevrilince Ayarlar'a eklenecek; o zamana kadar
/// uygulama Türkçedir. Yeni metinler yine de baştan iki dilde yazılır
/// (`lib/l10n/`).
enum AppLanguage {
  turkish(code: 'tr', region: 'TR'),
  english(code: 'en', region: 'US');

  const AppLanguage({required this.code, required this.region});

  final String code;
  final String region;

  /// Sesli okuma için: "tr-TR"
  String get voice => '$code-$region';

  /// Dinleme için: "tr_TR"
  String get hearing => '${code}_$region';

  /// Kayıt yoksa veya tanınmıyorsa Türkçe.
  static AppLanguage fromCode(String? code) =>
      values.where((l) => l.code == code).firstOrNull ?? turkish;
}
