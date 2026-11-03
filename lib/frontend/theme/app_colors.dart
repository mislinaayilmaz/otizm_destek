import 'package:flutter/material.dart';

/// Renk paleti.
///
/// Çocuk tarafı bilinçli olarak düşük doygunluklu, pastel tonlardan oluşur:
/// parlak kırmızı ve yüksek kontrastlı uyarı renkleri kullanılmaz.
abstract final class AppColors {
  // Ebeveyn arayüzü
  static const Color parentSeed = Color(0xFF4A7BA6);

  // Çocuk arayüzü
  static const Color childBackground = Color(0xFFF7F5F0);
  static const Color childSurface = Color(0xFFFFFFFF);
  static const Color childText = Color(0xFF3A3F47);
  static const Color childTextSoft = Color(0xFF6B717A);

  static const Color calmBlue = Color(0xFFA9C7E3);
  static const Color calmGreen = Color(0xFFB5D8B8);
  static const Color calmYellow = Color(0xFFF3E3A6);
  static const Color calmPeach = Color(0xFFF2C9B0);
  static const Color calmLavender = Color(0xFFCFC3E6);
  static const Color calmTeal = Color(0xFFA7D7D2);

  /// Olumlu geri bildirim (doğru cevap, tamamlanan adım).
  static const Color success = Color(0xFF7FB685);

  /// "Tekrar deneyelim" gibi nazik uyarılar; kırmızı yerine yumuşak turuncu.
  static const Color gentleWarning = Color(0xFFE5B27A);
}
