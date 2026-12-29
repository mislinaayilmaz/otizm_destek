import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/services/secret_store.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/parent_pin.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_services.dart';

/// Ebeveyn PIN'i: hesap başına ayrı, sınırlı denemeli.
void main() {
  late ProviderContainer container;
  late FakeSecretStore secrets;
  var now = DateTime(2026, 12, 29, 20);

  Future<void> start({Map<String, Object> prefs = const {}}) async {
    SharedPreferences.setMockInitialValues(prefs);
    secrets = FakeSecretStore();
    now = DateTime(2026, 12, 29, 20);
    container = ProviderContainer(
      overrides: [
        localStorageProvider.overrideWithValue(
          LocalStorage(await SharedPreferences.getInstance()),
        ),
        secretStoreProvider.overrideWithValue(secrets),
        pinClockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    container.listen(authControllerProvider, (_, _) {});
  }

  ParentPin pin() => container.read(parentPinProvider);
  AuthController auth() => container.read(authControllerProvider.notifier);
  Future<void> signIn() => auth().signIn('demo@otizm.app', '123456');

  test('hazır PIN yoktur; 1234 açmaz', () async {
    await start();
    await signIn();
    expect(await pin().isSet(), isFalse);
    expect((await pin().check('1234')).ok, isFalse);
  });

  test('her hesabın PIN\'i ayrıdır', () async {
    await start();
    await signIn();
    await pin().set('2580');
    expect((await pin().check('2580')).ok, isTrue);

    await auth().signOut();
    await auth().register('Başka Ebeveyn', 'baska@ornek.com', 'Sifre123!');
    expect(await pin().isSet(), isFalse);
    expect((await pin().check('2580')).ok, isFalse);

    await auth().signOut();
    await signIn();
    expect((await pin().check('2580')).ok, isTrue);
  });

  test('5 yanlıştan sonra doğru PIN de bekler; süre dolunca açılır', () async {
    await start();
    await signIn();
    await pin().set('2580');
    for (var i = 0; i < 4; i++) {
      expect((await pin().check('1111')).waitUntil, isNull);
    }
    final fifth = await pin().check('1111');
    expect(fifth.waitUntil, now.add(const Duration(minutes: 1)));
    expect((await pin().check('2580')).ok, isFalse, reason: 'bekleme sürüyor');

    now = now.add(const Duration(seconds: 61));
    expect((await pin().check('2580')).ok, isTrue);
    // Doğru PIN sayacı sıfırlar.
    expect((await pin().check('1111')).waitUntil, isNull);
  });

  test('bekleme uygulama yeniden açılınca da sürer', () async {
    await start();
    await signIn();
    await pin().set('2580');
    for (var i = 0; i < 5; i++) {
      await pin().check('1111');
    }
    container.invalidate(parentPinProvider);
    expect((await pin().check('2580')).ok, isFalse);
    expect(await pin().waitUntil(), isNotNull);
  });

  test('ebeveynin eskiden değiştirdiği PIN hesabına taşınır', () async {
    await start(prefs: {'parent_pin': '4826'});
    await signIn();
    expect(await pin().isSet(), isTrue);
    expect((await pin().check('4826')).ok, isTrue);
    expect(
      (await SharedPreferences.getInstance()).getString('parent_pin'),
      isNull,
      reason: 'düz metin kopya kalmaz',
    );
  });

  test('eski hazır PIN 1234 taşınmaz', () async {
    await start(prefs: {'parent_pin': '1234'});
    await signIn();
    expect(await pin().isSet(), isFalse);
  });
}
