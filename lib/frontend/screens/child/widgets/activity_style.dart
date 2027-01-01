import 'dart:ui';

import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

/// Her bölümün çocuk arayüzündeki sabit rengi ve kısa açıklaması.
/// Aynı bölüm her yerde aynı renkte görünür (öngörülebilirlik).
extension ActivityStyle on ActivityType {
  Color get color => switch (this) {
    ActivityType.companion => AppColors.sky,
    ActivityType.games => AppColors.lavender,
    ActivityType.videos => AppColors.peach,
    ActivityType.schedule => AppColors.butter,
    ActivityType.communication => AppColors.mint,
    ActivityType.walkie => AppColors.rose,
    ActivityType.calm => AppColors.aqua,
  };

  /// Ana ekrandaki kartın alt satırı; ebeveynin çocuğa okuması için.
  String hint(AppStrings strings) => switch (this) {
    ActivityType.companion => strings.hintCompanion,
    ActivityType.games => strings.hintGames,
    ActivityType.videos => strings.hintVideos,
    ActivityType.schedule => strings.hintSchedule,
    ActivityType.communication => strings.hintCards,
    ActivityType.walkie => strings.hintWalkie,
    ActivityType.calm => strings.hintCalm,
  };
}
