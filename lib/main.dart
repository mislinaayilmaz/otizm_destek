import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'data/local/local_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cihaz modu, eşleşme ve PIN gibi yerel ayarlar uygulama açılmadan okunur.
  final prefs = await SharedPreferences.getInstance();

  // TODO(firebase): Firebase.initializeApp() burada çağrılacak.

  runApp(
    ProviderScope(
      overrides: [localStorageProvider.overrideWithValue(LocalStorage(prefs))],
      child: const OtizmDestekApp(),
    ),
  );
}
