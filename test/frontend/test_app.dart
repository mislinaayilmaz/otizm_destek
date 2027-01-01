import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/child_settings.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/biometric_service.dart';
import 'package:otizm_destek/backend/services/listening_service.dart';
import 'package:otizm_destek/backend/services/location_service.dart';
import 'package:otizm_destek/backend/services/map_service.dart';
import 'package:otizm_destek/backend/services/notification_service.dart';
import 'package:otizm_destek/backend/services/phone_call_service.dart';
import 'package:otizm_destek/backend/services/secret_store.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';
import 'package:otizm_destek/backend/services/voice_audio_service.dart';
import 'package:otizm_destek/frontend/app.dart';
import 'package:otizm_destek/l10n/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_services.dart';
import '../support/texts.dart';

/// Testlerde ebeveynin önceden belirlediği PIN.
const testPin = '2580';

/// Testlerde cihaza bağlı servislerin yerine geçen sahteler.
class TestDevice {
  TestDevice({LocationService? location, ListeningService? ears, this.realMaps})
    : location = location ?? _istanbul(),
      ears = ears ?? UnavailableListeningService();

  /// Varsayılan: cihaz konumu biliyor ve ölçüm hemen döner.
  static FakeLocationService _istanbul() {
    final fix = LocationFix(
      latitude: 41.0082,
      longitude: 28.9784,
      at: DateTime.now(),
      accuracyM: 10,
    );
    return FakeLocationService(last: fix, fresh: fix);
  }

  final biometric = FakeBiometricAuth();
  final speech = DebugSpeechService();
  final notifier = FakeAlertNotifier();
  final player = FakeVoicePlayer();
  final phone = FakePhoneCaller();
  final maps = FakeMapService();

  /// Simülatördeki ekran turunda gerçek Apple Haritalar kullanılır.
  final MapService? realMaps;

  /// Demo ebeveyn ve çocuk cihazı için PIN önceden belirlenmiş olsun.
  final secrets = FakeSecretStore({
    'parent_pin_parent_demo': testPin,
    'parent_pin_cihaz': testPin,
  });
  final LocationService location;
  final ListeningService ears;
}

/// Uygulamayı demo verisiyle açar. Ekran süresi kısıtı testin saatinden
/// bağımsız olsun diye demo çocuğun kullanım saatleri 0–24 yapılır.
///
/// [signedIn]: ebeveynin oturumu önceki açılıştan açık kalmış olsun.
/// [choice]: ilk ekranda dokunulacak kart ("Çocuk" veya "Ebeveyn").
Future<(ProviderContainer, TestDevice)> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
  TestDevice? device,
  bool signedIn = false,
  String? choice,
  bool phoneSize = true,
  List<Override> overrides = const [],
}) async {
  // Testler Türkçe metinlerle yazılmıştır; İngilizcesi english_test.dart'ta.
  SharedPreferences.setMockInitialValues({'language': 'tr', ...prefs});
  final storage = LocalStorage(await SharedPreferences.getInstance());
  final fakes = device ?? TestDevice();
  final container = ProviderContainer(
    overrides: [
      localStorageProvider.overrideWithValue(storage),
      biometricAuthProvider.overrideWithValue(fakes.biometric),
      speechServiceProvider.overrideWithValue(fakes.speech),
      listeningServiceProvider.overrideWithValue(fakes.ears),
      voiceRecorderProvider.overrideWithValue(FakeVoiceRecorder()),
      voicePlayerProvider.overrideWithValue(fakes.player),
      alertNotifierProvider.overrideWithValue(fakes.notifier),
      locationServiceProvider.overrideWithValue(fakes.location),
      phoneCallerProvider.overrideWithValue(fakes.phone),
      mapServiceProvider.overrideWithValue(fakes.realMaps ?? fakes.maps),
      secretStoreProvider.overrideWithValue(fakes.secrets),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await container
      .read(childRepositoryProvider)
      .updateSettings(
        'child_demo',
        const ChildSettings(allowedFromHour: 0, allowedToHour: 24),
      );
  if (signedIn) {
    await container
        .read(authRepositoryProvider)
        .signIn(email: 'demo@otizm.app', password: '123456');
  }

  // Telefon boyutunda çiz (iPhone 16/17 Pro: 402 × 874 nokta).
  // Simülatörde çalışan ekran turunda gerçek ekran boyutu kullanılır.
  if (phoneSize) {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const OtizmDestekApp(),
    ),
  );
  await tester.pumpAndSettle();
  if (choice != null) await choose(tester, choice);
  return (container, fakes);
}

/// İlk ekranda "Çocuk" veya "Ebeveyn" kartına dokunur.
Future<void> choose(WidgetTester tester, String who) async {
  await tester.tap(find.text(who));
  await tester.pumpAndSettle();
}

/// Demo ebeveyn hesabıyla giriş yapar (kilit ekranına kadar).
Future<void> signInAsDemoParent(
  WidgetTester tester, {
  AppStrings? strings,
}) async {
  final texts = strings ?? turkish;
  if (find.text(texts.whoWillUse).evaluate().isNotEmpty) {
    await choose(tester, texts.parent);
  }
  await tester.enterText(find.byType(TextField).at(0), 'demo@otizm.app');
  await tester.enterText(find.byType(TextField).at(1), '123456');
  await tester.tap(find.text(texts.signIn));
  await tester.pumpAndSettle();
}

/// Ekrandaki rakam tuşlarıyla PIN girer.
Future<void> typePin(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.text(digit).last);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

/// Ana ekranda aşağıda kalan bir bölüm kartına kaydırıp dokunur.
Future<void> openSection(WidgetTester tester, String label) async {
  final scrollable = find.byType(Scrollable).first;
  await tester.scrollUntilVisible(
    find.text(label),
    200,
    scrollable: scrollable,
  );
  // Kart alttaki Sakinleş/Yardım çubuğunun arkasında kalmasın.
  await tester.drag(scrollable, const Offset(0, -160));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}
