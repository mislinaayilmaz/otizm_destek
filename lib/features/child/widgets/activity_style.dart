import 'dart:ui';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/activity_type.dart';

/// Her etkinliğin çocuk arayüzündeki sabit rengi.
/// Aynı etkinlik her yerde aynı renkte görünür (öngörülebilirlik).
extension ActivityStyle on ActivityType {
  Color get color => switch (this) {
    ActivityType.schedule => AppColors.calmBlue,
    ActivityType.communication => AppColors.calmGreen,
    ActivityType.emotions => AppColors.calmYellow,
    ActivityType.matching => AppColors.calmLavender,
    ActivityType.calm => AppColors.calmTeal,
  };
}
