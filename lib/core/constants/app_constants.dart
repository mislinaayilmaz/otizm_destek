/// Uygulama genelindeki sabitler.
///
/// Çocuk arayüzüne ait değerler, proje taslağındaki tasarım ilkelerinden gelir
/// (büyük dokunma alanı, ekranda az seçenek, sakin animasyon).
abstract final class AppConstants {
  /// Çocuk ekranlarındaki butonlar için en küçük dokunma alanı (dp).
  static const double childMinTouchSize = 64;

  /// Çocuk ana ekranında aynı anda gösterilecek en fazla etkinlik kartı.
  static const int childMaxHomeCards = 6;

  /// Çocuk modundan çıkmak için kilit ikonuna basılı tutma süresi.
  static const Duration childExitHoldDuration = Duration(seconds: 3);

  /// Sakinleşme köşesindeki bir nefes döngüsünün yarısı (al veya ver).
  static const Duration breathHalfCycle = Duration(seconds: 4);

  /// İlk kurulumda kullanılan ebeveyn PIN'i; ebeveyn ayarlardan değiştirir.
  static const String defaultParentPin = '1234';

  static const int pinLength = 4;
  static const int pairingCodeLength = 6;
}
