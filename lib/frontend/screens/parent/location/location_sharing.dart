import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/models/models.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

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

  factory LocationSharing.of(ChildStatus? status, AppStrings strings) {
    final access = status?.locationAccess;
    if (status == null || access == null) {
      return LocationSharing(
        icon: Icons.help_outline_rounded,
        color: AppColors.textSecondary,
        background: AppColors.background,
        title: strings.sharingUnknown,
        detail: strings.sharingUnknownHint,
      );
    }
    if (status.sharedPhone) {
      return LocationSharing(
        icon: Icons.phone_iphone_rounded,
        color: AppColors.primary,
        background: AppColors.primarySoft,
        title: strings.sharingThisPhone,
        detail: strings.sharingThisPhoneHint,
      );
    }
    if (access.granted && status.locationPrecise == false) {
      return LocationSharing._warning(
        strings.sharingApproximate,
        strings.sharingApproximateHint,
      );
    }
    return switch (access) {
      LocationAccess.always || LocationAccess.whileInUse => LocationSharing._ok(
        strings.sharingPrecise,
        strings.sharingPreciseHint,
      ),
      LocationAccess.notAsked => LocationSharing._warning(
        strings.sharingNotAsked,
        strings.sharingNotAskedHint,
      ),
      LocationAccess.denied => LocationSharing._off(
        strings.locationDenied,
        strings.sharingDeniedHint,
      ),
      LocationAccess.servicesOff => LocationSharing._off(
        strings.locationServicesOff,
        strings.sharingServicesHint,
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
