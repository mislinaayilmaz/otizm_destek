/// Uygulamanın dili.
///
/// Uygulama İngilizce açılır; ilk ekrandan ve Ayarlar'dan Türkçe seçilebilir.
/// Her metin iki dilde yazılır (`lib/l10n/`).
enum AppLanguage {
  english(code: 'en', region: 'US', label: 'English'),
  turkish(code: 'tr', region: 'TR', label: 'Türkçe');

  const AppLanguage({
    required this.code,
    required this.region,
    required this.label,
  });

  final String code;
  final String region;

  /// Seçim düğmesindeki adı; her dil kendi adıyla yazar.
  final String label;

  /// Sesli okuma için: "tr-TR"
  String get voice => '$code-$region';

  /// Dinleme için: "tr_TR"
  String get hearing => '${code}_$region';

  /// Kayıt yoksa veya tanınmıyorsa İngilizce.
  static AppLanguage fromCode(String? code) =>
      values.where((l) => l.code == code).firstOrNull ?? english;
}
