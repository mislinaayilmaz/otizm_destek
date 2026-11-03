import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:otizm_destek/backend/config/app_config.dart';
import 'package:otizm_destek/backend/firebase/firebase_options.dart';
import 'package:otizm_destek/backend/local/local_storage.dart';

import 'package:otizm_destek/frontend/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.usesFirebase) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  // Cihaz modu, eşleşme ve PIN gibi yerel ayarlar uygulama açılmadan okunur.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [localStorageProvider.overrideWithValue(LocalStorage(prefs))],
      child: const OtizmDestekApp(),
    ),
  );
}
