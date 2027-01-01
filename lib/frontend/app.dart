import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/frontend/theme/app_theme.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

import 'router.dart';

class OtizmDestekApp extends ConsumerWidget {
  const OtizmDestekApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Autism Support',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.parent(),
      locale: Locale(ref.watch(languageProvider).code),
      supportedLocales: AppStrings.supportedLocales,
      localizationsDelegates: AppStrings.localizationsDelegates,
      routerConfig: router,
    );
  }
}
