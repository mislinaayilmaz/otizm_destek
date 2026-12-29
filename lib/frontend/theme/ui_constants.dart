import 'package:flutter/widgets.dart';

/// Boşluklar: tüm ekranlarda aynı ölçüler kullanılır (4'ün katları).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Standart sayfa kenar boşluğu.
  static const EdgeInsets page = EdgeInsets.all(lg);
}

/// Köşe yuvarlaklıkları.
abstract final class AppRadius {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Çocuk arayüzüne özel ölçüler.
///
/// Değerler proje taslağındaki tasarım ilkelerinden gelir:
/// büyük dokunma alanı, ekranda az seçenek, sakin ve yavaş animasyon.
abstract final class ChildUi {
  /// Butonlar için en küçük dokunma alanı (dp).
  static const double minTouchSize = 64;

  /// Ana ekranda aynı anda gösterilecek en fazla bölüm kartı.
  static const int maxHomeCards = 6;

  /// Alttaki Yardım çubuğunun yüksekliği: 72 noktalık düğme ve iç boşluk.
  static const double dockHeight = 92;

  /// Sayfa içeriği çubuğun altında kalmasın diye bırakılan boşluk:
  /// çubuk + alt kenar payı + iPhone ana ekran çizgisi alanı (34) + nefes payı.
  static const double dockClearance = dockHeight + 8 + 34 + 24;

  /// Sakinleşme köşesindeki bir nefes döngüsünün yarısı (al veya ver).
  static const Duration breathHalfCycle = Duration(seconds: 4);

  /// Bulut'un, çocuğun cevabını beklediği süre. Otizmli çocuklar soruyu
  /// işlemek için uzun zamana ihtiyaç duyabilir.
  static const Duration answerPatience = Duration(seconds: 12);

  /// Bulut'un cevap beklemediği iki sözü arasındaki ara.
  static const Duration pauseBetweenLines = Duration(milliseconds: 1500);

  /// Doğru cevaptan sonra yeni tura geçmeden önceki sakin bekleme.
  static const Duration pauseAfterCorrect = Duration(milliseconds: 1500);
}
