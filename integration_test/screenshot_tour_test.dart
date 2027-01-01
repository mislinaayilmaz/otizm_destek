import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/location_service.dart';
import 'package:otizm_destek/backend/services/map_service.dart';
import 'package:otizm_destek/frontend/router.dart';
import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/calm/bulut_orb.dart';

import '../test/support/fake_services.dart';
import '../test/frontend/test_app.dart';

/// Simülatörde uygulamanın tüm ana ekranlarını gezip ekran görüntüsü alır.
///
/// Çalıştırma (simülatör kimliğiyle):
///   flutter drive --driver=test_driver/integration_test.dart \
///     --target=integration_test/screenshot_tour_test.dart -d SIMULATOR_ID
/// Görüntüler: build/screenshots/
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> shot(WidgetTester tester, String name) async {
    await tester.pump(const Duration(milliseconds: 600));
    await binding.takeScreenshot(name);
  }

  Future<void> settle(WidgetTester tester, [int ms = 1200]) async {
    for (var t = 0; t < ms; t += 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapText(
    WidgetTester tester,
    String text, {
    int ms = 1200,
  }) async {
    await tester.tap(find.text(text).first);
    await settle(tester, ms);
  }

  Future<void> pin(WidgetTester tester, String digits) async {
    for (final d in digits.split('')) {
      await tester.tap(find.text(d).last);
      await tester.pump(const Duration(milliseconds: 150));
    }
    await settle(tester, 600);
  }

  /// Çocuk sayfalarındaki büyük yuvarlak geri düğmesi.
  Future<void> childBack(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
    await settle(tester);
  }

  testWidgets('ekran turu', (tester) async {
    // Konum gerçek servisten gelir: simülatöre verilen konum çocuk modunda yazılır.
    // Harita, adres ve yol da gerçek Apple Haritalar'dan gelir.
    final device =
        TestDevice(
            location: DeviceLocationService(),
            realMaps: AppleMapService(),
          )
          ..biometric.available = false
          ..notifier.allowed = false;
    final (container, _) = await pumpApp(
      tester,
      device: device,
      phoneSize: false,
    );
    // Çocuk evde, okul biraz ileride.
    final children = container.read(childRepositoryProvider);
    const home = SavedPlace(
      id: 'ev',
      name: 'Ev',
      latitude: 40.9900,
      longitude: 29.0300,
      lockOutside: true,
    );
    await children.updatePlaces('child_demo', const [home]);
    await children.updateLocation(
      'child_demo',
      40.9850,
      29.0262,
      accuracyM: 20,
    );
    // Ebeveynin veya çocuğun başka telefondan verdiği cevap.
    Future<void> answerCall(AlertStatus status) => container
        .read(communicationRepositoryProvider)
        .updateAlertStatus(
          'child_demo',
          container.read(mockDatabaseProvider).alerts['child_demo']!.last.id,
          status,
        );

    await shot(tester, '01_kim_kullanacak');

    // --- Ebeveyn ---
    await tapText(tester, 'Ebeveyn');
    await shot(tester, '02_giris');
    await tapText(tester, 'Şifremi unuttum');
    await shot(tester, '02a_sifremi_unuttum');
    await tester.enterText(find.byType(TextField), 'demo@otizm.app');
    FocusManager.instance.primaryFocus?.unfocus();
    await tapText(tester, 'Gönder');
    await shot(tester, '02b_sifre_kodu');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(0), '0555 123 45 67');
    await settle(tester);
    await shot(tester, '02d_telefonla_giris');
    await tester.enterText(find.byType(TextField).at(0), 'demo@otizm.app');
    await settle(tester);
    await tester.enterText(find.byType(TextField).at(1), '123456');
    FocusManager.instance.primaryFocus?.unfocus();
    await tapText(tester, 'Giriş yap');
    await shot(tester, '03_kilit_pin');
    await tapText(tester, 'PIN\'imi unuttum');
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester);
    await shot(tester, '03a_hesap_dogrulama');
    FocusManager.instance.primaryFocus?.unfocus();
    await tapText(tester, 'Onayla');
    await pin(tester, '1234');
    await shot(tester, '03b_yeni_pin');
    await pin(tester, '4826');
    await pin(tester, '4826');
    await shot(tester, '04a_bildirim_izni');
    await tapText(tester, 'Şimdi değil');
    await shot(tester, '04_ebeveyn_ana');

    // Profil düzenleme: ilgi alanları, arama ve kaydetmeden çıkma sorusu.
    await tester.tap(find.byTooltip('Profili düzenle'));
    await settle(tester);
    await shot(tester, '04b_cocuk_profili');
    await tester.ensureVisible(find.text('İlgi alanı seç'));
    await settle(tester, 300);
    await tapText(tester, 'İlgi alanı seç');
    await shot(tester, '04c_ilgi_alanlari');
    await tester.enterText(find.byType(TextField).last, 'tren');
    await settle(tester);
    await tester.tap(find.byType(FilterChip).first);
    await shot(tester, '04d_ilgi_arama');
    await tester.tap(find.byType(BackButton).last);
    await settle(tester);
    await shot(tester, '04e_profil_degisti');
    await tester.tap(find.byType(BackButton).last);
    await settle(tester);
    await shot(tester, '04f_kaydetmeden_cik');
    await tapText(tester, 'Kaydetmeden çık');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await settle(tester);
    await shot(tester, '05_ebeveyn_ana_alt');

    // Çocuğun telefonu kodu girer, ebeveyn onaylar.
    container.read(mockDatabaseProvider).autoApproveDevices = false;
    await tester.ensureVisible(find.text('Cihaz eşleştir'));
    await settle(tester, 300);
    await tapText(tester, 'Cihaz eşleştir');
    await shot(tester, '05a_telefon_bagla');
    final code = tester.widget<SelectableText>(find.byType(SelectableText));
    await container.read(childRepositoryProvider).requestPairing(code.data!);
    await settle(tester);
    await shot(tester, '05b_telefon_onayi');
    await tapText(tester, 'Aynı, onayla');
    await shot(tester, '05c_telefon_baglandi');
    await tapText(tester, 'Tamam');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1500));
    await settle(tester, 600);

    await tapText(tester, 'Konum', ms: 4000);
    await shot(tester, '06_konum');
    await tapText(tester, 'Yol tarifi', ms: 5000);
    await shot(tester, '06a_yol_tarifi');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await settle(tester);
    await shot(tester, '06b_konum_alt');
    await tapText(tester, 'Ev', ms: 3000);
    await shot(tester, '06c_yer_duzenle');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tapText(tester, 'Telsiz');
    await shot(tester, '07_ebeveyn_telsiz');
    await tapText(tester, 'Ayarlar');
    await shot(tester, '08_ayarlar');
    await tapText(tester, 'Bilgilerimi güncelle');
    await shot(tester, '08a_bilgilerim');
    await tapText(tester, 'Telefon');
    await shot(tester, '08b_telefon_ekle');
    await tester.tapAt(const Offset(20, 80));
    await settle(tester);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Çıkış yap'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tapText(tester, 'Çıkış yap');
    await shot(tester, '08c_cikis_onayi');
    await tapText(tester, 'Vazgeç');
    await tapText(tester, 'Ana Sayfa');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
    await settle(tester);
    await tapText(tester, 'Raporlar');
    await shot(tester, '09_raporlar');
    for (final name in ['09a_raporlar_orta', '09b_raporlar_alt']) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -650));
      await settle(tester);
      await shot(tester, name);
    }
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tapText(tester, 'Kısıtlamalar');
    await shot(tester, '10_kisitlamalar');
    await tester.tap(find.byType(BackButton));
    await settle(tester);

    // --- Aynı telefonda çocuk moduna geçiş ---
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 800));
    await settle(tester);
    await tapText(tester, 'Çocuk moduna geç');
    await shot(tester, '11_cocuk_ana');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await settle(tester);
    await shot(tester, '12_cocuk_ana_alt');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 500));
    await settle(tester);

    await tapText(tester, 'Üzgün', ms: 1500);
    await shot(tester, '13_bulut_uzgun');
    await childBack(tester);
    await tapText(tester, 'Mutlu', ms: 1500);
    await shot(tester, '14_bulut_mutlu');
    await childBack(tester);

    await openSection(tester, 'Oyunlar');
    await shot(tester, '15_oyunlar');
    for (final (title, name) in [
      ('Renkler', '16_oyun_renkler'),
      ('Sayalım', '17_oyun_sayalim'),
      ('Duygular', '18_oyun_duygular'),
      ('Sırala', '19_oyun_sirala'),
      ('Hafıza', '20_oyun_hafiza'),
    ]) {
      await tapText(tester, title);
      await shot(tester, name);
      await childBack(tester);
    }
    await childBack(tester);

    await openSection(tester, 'Videolar');
    await shot(tester, '21_videolar');
    await tapText(tester, 'Ellerimizi Yıkayalım', ms: 4000);
    await shot(tester, '22_video_oynatici');
    await childBack(tester);
    await childBack(tester);

    await openSection(tester, 'Günüm');
    await shot(tester, '23_gunum');
    await childBack(tester);
    await openSection(tester, 'Kartlar');
    await shot(tester, '24_kartlar');
    await childBack(tester);
    await openSection(tester, 'Telsiz');
    await shot(tester, '25_cocuk_telsiz');
    await childBack(tester);

    await tapText(tester, 'Yardım', ms: 1500);
    await shot(tester, '26_yardim');
    // Sakinleşme ekranına yardım ekranındaki öneriden gidilir.
    await tapText(tester, 'Birlikte nefes alalım', ms: 2500);
    await shot(tester, '27_sakinles');
    await tapText(tester, 'Masal anlat', ms: 1500);
    await tapText(tester, 'Kaplumbağa', ms: 1500);
    await shot(tester, '27f_sakinles_masal');
    await tester.tap(find.byType(BulutOrb));
    await settle(tester, 3500);
    await shot(tester, '27g_sakinles_sessiz');
    await tapText(tester, 'Konuşalım', ms: 1500);
    // Ebeveyn cevap verince haber her çocuk ekranında görünür.
    await answerCall(AlertStatus.acknowledged);
    await settle(tester);
    await shot(tester, '27a_sakinles_ailen_geliyor');
    await childBack(tester);
    await shot(tester, '27b_ana_ailen_geliyor');
    await openSection(tester, 'Telsiz');
    await shot(tester, '27d_telsiz_ailen_geliyor');
    await childBack(tester);
    await answerCall(AlertStatus.cancelled);
    await settle(tester);

    // Kayıtlı yer uzaktaysa çocuk "dışarıda" sayılır, oyunlar kapanır.
    await children.updatePlaces('child_demo', [
      home.copyWith(latitude: 41.0100, longitude: 29.0600),
    ]);
    await settle(tester, 3000);
    await shot(tester, '27h_disarida');
    await children.updatePlaces('child_demo', const []);
    await settle(tester, 2000);

    // Süre dolunca mola ekranı; Yardım yine çağrı gönderir.
    await container
        .read(localStorageProvider)
        .setUsedMinutesOn('child_demo', DateTime.now(), 15);
    await container
        .read(childRepositoryProvider)
        .updateSettings(
          'child_demo',
          const ChildSettings(
            allowedFromHour: 0,
            allowedToHour: 24,
            dailyLimitMinutes: 15,
          ),
        );
    await settle(tester);
    await shot(tester, '27c_mola');
    await tapText(tester, 'Yardım', ms: 1500);

    // --- Ebeveyne geri dön: Face ID ile, açık yardım çağrısı ekrana düşer ---
    await childBack(tester);
    device.biometric.available = true;
    await tapText(tester, 'Ebeveyn', ms: 2500);
    await shot(tester, '28_ebeveyn_acil_uyari');

    // Çocuk modu açıkken simülatörün konumu (gerçek konum servisi) yazıldı.
    // Önceden: xcrun simctl privacy <KİMLİK> grant location <paket>
    //          xcrun simctl location <KİMLİK> set 40.9900,29.0300
    await tapText(tester, 'Gördüm, geliyorum', ms: 1500);
    // "Konum" hem hızlı işlem kartında hem alt menüde var; alt menüdeki sekme.
    await tester.tap(find.text('Konum').last);
    await settle(tester, 1500);
    await shot(tester, '29_konum_cocuktan_sonra');
  });

  testWidgets('çocuğun telefonu: eşleştirme, çıkış PIN\'i ve konum kurulumu', (
    tester,
  ) async {
    // İzin penceresi simülatörde testi kilitler; burada sahte servis kullanılır.
    final device = TestDevice(
      location: FakeLocationService(state: LocationAccess.notAsked),
    )..secrets.values.clear();
    final (container, _) = await pumpApp(
      tester,
      device: device,
      phoneSize: false,
      overrides: [
        authRepositoryProvider.overrideWith(
          (ref) => FakeEmailLinkAuth(ref.watch(mockDatabaseProvider)),
        ),
      ],
    );
    container.read(mockDatabaseProvider).autoApproveDevices = false;
    await tapText(tester, 'Ebeveyn');
    await tapText(tester, 'Şifremi unuttum');
    await tester.enterText(find.byType(TextField), 'demo@otizm.app');
    FocusManager.instance.primaryFocus?.unfocus();
    await tapText(tester, 'Gönder');
    await shot(tester, '02c_sifre_baglantisi');
    await tapText(tester, 'Girişe dön');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    await tapText(tester, 'Çocuk');
    await shot(tester, '11d_kod_gir');
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester, 300);
    FocusManager.instance.primaryFocus?.unfocus();
    await tapText(tester, 'Eşleştir');
    await shot(tester, '11c_onay_bekleniyor');
    await container
        .read(childRepositoryProvider)
        .approveDevice('child_demo', MockDatabase.thisDeviceId);
    await settle(tester);
    await shot(tester, '11b_cikis_pini');
    await pin(tester, '4826');
    await pin(tester, '4826');
    await shot(tester, '11a_konum_kurulumu');
    await tapText(tester, 'Şimdi değil');

    // Ebeveynin kapattığı bölüm açıkken görünen ekran.
    await container
        .read(childRepositoryProvider)
        .updateSettings(
          'child_demo',
          ChildSettings(
            allowedFromHour: 0,
            allowedToHour: 24,
            enabledActivities: {...ActivityType.values}
              ..remove(ActivityType.communication),
          ),
        );
    await settle(tester);
    container
        .read(routerProvider)
        .go(Routes.childActivity(ActivityType.communication));
    await settle(tester);
    await shot(tester, '27e_kapali_bolum');
  });

  testWidgets('birden fazla çocuk: hangisi kullanacak?', (tester) async {
    final (container, _) = await pumpApp(
      tester,
      signedIn: true,
      phoneSize: false,
    );
    await container
        .read(childRepositoryProvider)
        .addChild(parentId: 'parent_demo', name: 'Ece', age: 6, avatar: '🐰');
    await settle(tester);
    await tapText(tester, 'Çocuk');
    await shot(tester, '01a_hangi_cocuk');
  });
}
