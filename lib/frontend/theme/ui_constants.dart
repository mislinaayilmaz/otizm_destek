import 'package:flutter/widgets.dart';

/// Boşluklar: tüm ekranlarda aynı ölçüler kullanılır.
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
  static const double md = 20;
  static const double lg = 28;
}

/// Çocuk arayüzüne özel ölçüler.
///
/// Değerler proje taslağındaki tasarım ilkelerinden gelir:
/// büyük dokunma alanı, ekranda az seçenek, sakin ve yavaş animasyon.
abstract final class ChildUi {
  /// Butonlar için en küçük dokunma alanı (dp).
  static const double minTouchSize = 64;

  /// Ana ekranda aynı anda gösterilecek en fazla etkinlik kartı.
  static const int maxHomeCards = 6;

  /// Sağ alttaki sakinleşme butonunun kapladığı alan; içerik bunun altında kalmasın.
  static const double calmButtonClearance = 104;

  /// Çocuk modundan çıkmak için kilide basılı tutma süresi.
  static const Duration exitHoldDuration = Duration(seconds: 3);

  /// Sakinleşme köşesindeki bir nefes döngüsünün yarısı (al veya ver).
  static const Duration breathHalfCycle = Duration(seconds: 4);
}
