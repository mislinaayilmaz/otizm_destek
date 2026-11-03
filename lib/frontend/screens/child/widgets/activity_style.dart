import 'dart:ui';

import 'package:otizm_destek/backend/models/activity_type.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';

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
  String get hint => switch (this) {
    ActivityType.companion => 'Bulut ile sohbet et',
    ActivityType.games => 'Eğitici oyunlar',
    ActivityType.videos => 'İzle ve öğren',
    ActivityType.schedule => 'Bugünkü adımlar',
    ActivityType.communication => 'Ne istediğini göster',
    ActivityType.walkie => 'Ailenle konuş',
    ActivityType.calm => 'Yavaşça nefes al',
  };
}
