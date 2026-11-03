import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';

import 'app_colors.dart';

/// Ebeveyn ve çocuk modları için iki ayrı tema.
abstract final class AppTheme {
  /// Ebeveyn arayüzü: standart Material 3.
  static ThemeData parent() {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.parentSeed),
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
    );
  }

  /// Çocuk arayüzü: büyük yazı, büyük dokunma alanı, dalga (ripple) efekti yok.
  ///
  /// Dokunma dalgası bazı çocuklar için fazla uyarıcı olabildiği için kapatıldı.
  static ThemeData child() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.calmBlue,
        surface: AppColors.childSurface,
      ),
      useMaterial3: true,
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.childBackground,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textTheme: base.textTheme
          .apply(
            bodyColor: AppColors.childText,
            displayColor: AppColors.childText,
          )
          .copyWith(
            headlineMedium: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: AppColors.childText,
            ),
            titleLarge: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.childText,
            ),
            bodyLarge: const TextStyle(
              fontSize: 20,
              color: AppColors.childText,
            ),
          ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.childBackground,
        foregroundColor: AppColors.childText,
        elevation: 0,
        centerTitle: true,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.square(ChildUi.minTouchSize),
          textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }
}
