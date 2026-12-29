import 'package:flutter/material.dart';

/// Renk paleti.
///
/// Ebeveyn tarafı: açık gri zemin, beyaz kartlar, tek bir sakin vurgu rengi.
/// Çocuk tarafı: sıcak krem zemin, düşük doygunluklu pastel kartlar;
/// parlak kırmızı ve yanıp sönen uyarı renkleri yoktur.
abstract final class AppColors {
  // --- Ebeveyn ---
  static const background = Color(0xFFF5F6FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFEFF1F7);
  static const border = Color(0xFFE5E8EF);
  static const textPrimary = Color(0xFF1C2333);
  static const textSecondary = Color(0xFF6A7285);

  static const primary = Color(0xFF4C6FFF);
  static const primarySoft = Color(0xFFE9EDFF);
  static const success = Color(0xFF2EB67D);
  static const successSoft = Color(0xFFE3F6EE);
  static const warning = Color(0xFFE59A2F);
  static const warningSoft = Color(0xFFFDF2E0);

  /// Yalnızca acil yardım çağrısı için.
  static const danger = Color(0xFFE8574A);
  static const dangerSoft = Color(0xFFFDECEA);

  // --- Çocuk ---
  static const childBackground = Color(0xFFFFF9F3);
  static const childSurface = Color(0xFFFFFFFF);
  static const childText = Color(0xFF34404F);
  static const childTextSoft = Color(0xFF6E7887);

  static const sky = Color(0xFFCFE4F8);
  static const mint = Color(0xFFCDEDDC);
  static const butter = Color(0xFFF8E9B8);
  static const peach = Color(0xFFF8D7C6);
  static const lavender = Color(0xFFDFD6F4);
  static const aqua = Color(0xFFC9ECE7);
  static const rose = Color(0xFFF7D3DC);

  /// Bulut'un konuşurken çevresinde dalgalanan ışık.
  static const glow = [
    Color(0xFFB5A6F0),
    Color(0xFF8FC3F7),
    Color(0xFF8FDCD2),
    Color(0xFFD8B4F0),
  ];

  /// Çocuğun "Yardım" düğmesi: fark edilir ama korkutmayan yumuşak mercan.
  static const help = Color(0xFFF5B7AB);

  /// Olumlu geri bildirim (doğru cevap, tamamlanan adım).
  static const childSuccess = Color(0xFF6DBB8C);

  /// "Tekrar deneyelim" gibi nazik yönlendirmeler; kırmızı yerine yumuşak turuncu.
  static const gentleWarning = Color(0xFFD9A066);
}
