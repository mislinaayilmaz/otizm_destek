# Otizm Destek

Otizmli çocuklar ve aileleri için Flutter ile geliştirilen bitirme projesi.
Tek uygulama iki modda çalışır:

- **Ebeveyn modu** (ebeveynin telefonu): çocuk profilleri, canlı durum ("şu an ne yapıyor"),
  konum, ekran süresi ve içerik kısıtlamaları, görsel program düzenleme, raporlar.
- **Çocuk modu** (çocuğun cihazı): sade, sakin, büyük kartlı arayüz; görsel günlük program,
  konuşma kartları, duygu günlüğü, eşleştirme oyunu, sakinleşme köşesi.

## Çalıştırma

```bash
flutter pub get
flutter run
flutter test
```

Şimdilik veriler bellekte tutulur (Firebase henüz bağlı değil). Uygulama her açılışta
aynı demo verisiyle başlar:

| | |
| --- | --- |
| Ebeveyn girişi | `demo@otizm.app` / `123456` |
| Çocuk cihazı eşleştirme kodu | `123456` |
| Ebeveyn PIN'i (çocuk modundan çıkış) | `1234` |

Çocuk modundan çıkmak için sağ üstteki kilide **3 saniye basılı tutun**, ardından PIN'i girin.

## Mimari

Katmanlar yukarıdan aşağıya bağımlıdır; alttaki katman üsttekini bilmez.

```
Ekranlar (features/*/screens)          ← yalnızca gösterir, kullanıcı etkileşimini alır
      │ ref.watch / ref.read
Denetleyiciler ve sağlayıcılar          ← Riverpod: durum (oturum, mod, eşleşme) ve canlı veri akışları
(features/*/controllers, data_providers)
      │
Saf iş kuralları (features/*/logic)     ← arayüzden bağımsız, test edilen kurallar
      │
Repository arayüzleri (data/repositories) ← "ne yapılabilir" sözleşmesi
      │
Uygulamalar: data/mock  (şimdi)         ← bellek içi sahte veritabanı
             data/firebase (sonra)      ← Firestore, Auth, Storage, FCM
```

**Neden böyle?** Ekranlar hiçbir zaman doğrudan Firebase'e dokunmaz. Firebase'e geçerken
yalnızca `data/firebase/` altında yeni repository sınıfları yazılır ve
[repository_providers.dart](lib/data/repositories/repository_providers.dart) dosyasında
`Mock...` yerine `Firestore...` verilir; ekranların hiçbiri değişmez.

### Yönlendirme ve modlar

[router.dart](lib/app/router.dart) cihaz moduna göre kullanıcının nerede olabileceğine karar verir:

| Cihaz modu | Koşul | Gidilen yer |
| --- | --- | --- |
| Seçilmedi | — | `/welcome` (mod seçimi) |
| Ebeveyn | Giriş yok | `/login` |
| Ebeveyn | Giriş var | `/parent/...` |
| Çocuk | Eşleşme yok | `/pair` |
| Çocuk | Eşleşmiş | `/child/...` |

Çocuk ekranlarının hepsi [ChildShell](lib/features/child/shell/child_shell.dart) içinde açılır.
Kabuk çocuk temasını uygular, kullanım süresini sayar, kısıtlama aşılınca
[mola ekranını](lib/features/child/shell/break_screen.dart) gösterir, konumu 5 dakikada bir
gönderir ve her ekranda aynı yerde sakinleşme butonunu tutar.

Her etkinlik ekranı [ChildPage](lib/features/child/widgets/child_page.dart) ile sarılır. Bu da
[ActivityScope](lib/features/child/widgets/activity_scope.dart) sayesinde ebeveyne
"şu an bu etkinlikte" bilgisini gönderir ve çıkışta süre + doğru/yanlış sayısıyla oturum kaydeder.

## Klasör yapısı

```
lib/
├── main.dart                      Giriş noktası; yerel ayarları yükler
├── app/                           Uygulama düzeyi yapılandırma
│   ├── app.dart                   MaterialApp
│   ├── router.dart                Tüm sayfalar ve yönlendirme kuralları
│   ├── routes.dart                Adres sabitleri
│   └── theme/                     Renkler, ebeveyn ve çocuk temaları
├── core/                          Özelliklerden bağımsız yardımcılar
│   ├── constants/                 Dokunma alanı, PIN uzunluğu vb.
│   ├── errors/                    Kullanıcıya gösterilen hata tipi
│   ├── services/                  Konum, sesli okuma (şimdilik sahte)
│   └── utils/                     Zaman biçimi, kimlik üretici
├── data/                          Veri katmanı
│   ├── models/                    ParentUser, ChildProfile, ChildSettings, ...
│   ├── repositories/              Soyut sözleşmeler + sağlayıcılar
│   ├── mock/                      Bellek içi uygulamalar ve demo verisi
│   ├── local/                     Cihaza özel ayarlar (mod, eşleşme, PIN)
│   └── data_providers.dart        Canlı veri akışları (çocuk, durum, program...)
├── features/                      Her özellik kendi klasöründe
│   ├── mode_select/               "Bu cihazı kim kullanacak?"
│   ├── auth/                      Ebeveyn giriş / kayıt
│   ├── pairing/                   Çocuk cihazını profile bağlama
│   ├── lock/                      Ebeveyn PIN penceresi
│   ├── parent/                    Ebeveyn modu
│   │   ├── screens/               Ana sayfa, çocuk detayı, kısıtlamalar, program, konum, raporlar
│   │   ├── logic/                 Rapor hesapları
│   │   └── widgets/
│   └── child/                     Çocuk modu
│       ├── shell/                 Ortak kabuk ve mola ekranı
│       ├── home/                  Çocuk ana ekranı
│       ├── activities/            Her etkinlik kendi klasöründe
│       │   ├── schedule/          Görsel günlük program
│       │   ├── communication/     Konuşma kartları (AAC)
│       │   ├── emotions/          Duygu günlüğü
│       │   ├── matching/          Eşleştirme oyunu (+ oyun kuralları)
│       │   └── calm/              Sakinleşme köşesi
│       ├── logic/                 Ekran süresi kuralı
│       └── widgets/               ChildPage, ActivityScope, çıkış kilidi
└── shared/widgets/                Birden fazla özellikte kullanılan bileşenler
```

**Yeni bir çocuk etkinliği eklemek:** `ActivityType` enum'una değer ekle →
`features/child/activities/<ad>/` altında `ChildPage` kullanan ekranı yaz →
`router.dart` içindeki `_activityScreen` eşlemesine ekle → `activity_style.dart`'ta rengini ver.

## Çocuk arayüzü tasarım ilkeleri (kodda nerede?)

| İlke | Uygulama |
| --- | --- |
| Sakin renkler | [app_colors.dart](lib/app/theme/app_colors.dart): pastel palet, kırmızı yok |
| Az uyarıcı | [app_theme.dart](lib/app/theme/app_theme.dart): dokunma dalgası kapalı; ebeveyn animasyonları kapatabilir |
| Büyük dokunma alanı | `AppConstants.childMinTouchSize = 64`, [BigCardButton](lib/shared/widgets/big_card_button.dart) |
| Az seçenek | Ana ekranda en fazla 6 kart |
| Öngörülebilirlik | Sabit başlık/geri butonu yeri, "Şimdi → Sonra" kartları, her etkinliğin sabit rengi |
| Ceza yok | Eşleştirmede yanlış cevapta "Tekrar deneyelim", hata sesi yok |
| Kontrollü çıkış | 3 sn basılı tutma + PIN; geri tuşu ana ekranda devre dışı |

## Sonraki adımlar

`TODO(...)` yorumları kodda ilgili yerleri işaretler (`TODO(firebase)`, `TODO(konum)`, `TODO(ses)`...).

1. Firebase: `flutterfire configure`, `data/firebase/` repository'leri, Firestore güvenlik kuralları
2. Gerçek konum (`geolocator`) ve harita (`google_maps_flutter`), güvenli bölgeler
3. Sesli okuma (`flutter_tts`, tr-TR)
4. Bildirimler (FCM): güvenli bölge, sakinleşme köşesi, SOS
5. Sosyal hikayeler, ses-kelime oyunu, rapor grafikleri
