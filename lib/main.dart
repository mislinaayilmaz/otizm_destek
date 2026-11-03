import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/app_config.dart';
import 'data/local/local_storage.dart';
import 'firebase_options.dart';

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
