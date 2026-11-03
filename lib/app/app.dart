import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'router.dart';
import 'theme/app_theme.dart';

class OtizmDestekApp extends ConsumerWidget {
  const OtizmDestekApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Otizm Destek',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.parent(),
      routerConfig: router,
    );
  }
}
