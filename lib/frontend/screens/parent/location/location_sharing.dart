import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/models/models.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';

/// Çocuğun telefonundaki konum izninin ebeveyne nasıl anlatılacağı.
class LocationSharing {
  const LocationSharing({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    this.detail,
    this.needsAction = false,
  });

  const LocationSharing._ok(this.title, [this.detail])
    : needsAction = false,
      icon = Icons.check_circle_rounded,
      color = AppColors.success,
      background = AppColors.successSoft;

  const LocationSharing._warning(this.title, [this.detail])
    : needsAction = true,
      icon = Icons.info_rounded,
      color = AppColors.warning,
      background = AppColors.warningSoft;

  const LocationSharing._off(this.title, [this.detail])
    : needsAction = true,
      icon = Icons.location_off_rounded,
      color = AppColors.danger,
      background = AppColors.dangerSoft;

  factory LocationSharing.of(ChildStatus? status) {
    final access = status?.locationAccess;
    if (status == null || access == null) {
      return const LocationSharing(
        icon: Icons.help_outline_rounded,
        color: AppColors.textSecondary,
        background: AppColors.background,
        title: 'Bilinmiyor',
        detail:
            'Çocuğun cihazında uygulama açılınca izin durumu burada görünür.',
      );
    }
    if (status.sharedPhone) {
      return const LocationSharing(
        icon: Icons.phone_iphone_rounded,
        color: AppColors.primary,
        background: AppColors.primarySoft,
        title: 'Bu telefon',
        detail:
            'Çocuk modu sizin telefonunuzda açılıyor; gösterilen yer bu '
            'telefonun konumu.',
      );
    }
    if (access.granted && status.locationPrecise == false) {
      return const LocationSharing._warning(
        'Yaklaşık konum',
        'Konum kilometreler düzeyinde. Çocuğun cihazında Ayarlar → Otizm '
            'Destek → Konum → "Kesin Konum"u açın.',
      );
    }
    return switch (access) {
      LocationAccess.always ||
      LocationAccess.whileInUse => const LocationSharing._ok(
        'Açık · Kesin',
        'Çocuk modu açıkken, ekran kilitlense de gelir. Çocuk uygulamayı '
            'kaydırıp tamamen kapatırsa durur.',
      ),
      LocationAccess.notAsked => const LocationSharing._warning(
        'İzin henüz verilmedi',
        'Çocuğun cihazında uygulamayı açın ve "Konum paylaşımı" ekranında '
            '"İzinleri ver"e dokunun.',
      ),
      LocationAccess.denied => const LocationSharing._off(
        'Konum izni kapalı',
        'Çocuğun cihazında Ayarlar → Otizm Destek → Konum → '
            '"Uygulamayı Kullanırken"i seçin.',
      ),
      LocationAccess.servicesOff => const LocationSharing._off(
        'Konum Servisleri kapalı',
        'Çocuğun cihazında Ayarlar → Gizlilik ve Güvenlik → Konum '
            'Servisleri\'ni açın.',
      ),
    };
  }

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String? detail;

  /// Ebeveynin bir şey yapması gerekiyor; ekranda öne alınır.
  final bool needsAction;
}
