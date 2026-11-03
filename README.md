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
flutter run                                   # demo verisiyle (kurulum gerekmez)
flutter run --dart-define=BACKEND=firebase    # gerçek Firebase projesiyle (otizm-destek)
flutter test
```

> **Hedef platform:** şimdilik yalnızca **iOS**; geliştirme ve kontroller iPhone simülatöründe yapılır.
> `android/` ve `web/` klasörleri ileride gerekirse diye duruyor ama bakımı yapılmıyor.

VS Code'da aynı iki seçenek **Çalıştır ve Hata Ayıkla** menüsünde hazır:
"Otizm Destek (Firebase)" ve "Otizm Destek (Demo verisi)".

```
```

Demo modunda uygulama her açılışta aynı örnek veriyle başlar:

| | |
| --- | --- |
| Ebeveyn girişi | `demo@otizm.app` / `123456` |
| Çocuk cihazı eşleştirme kodu | `123456` |
| Ebeveyn PIN'i (çocuk modundan çıkış) | `1234` |

Çocuk modundan çıkmak için sağ üstteki kilide **3 saniye basılı tutun**, ardından PIN'i girin.

## Proje yapısı

Kod iki ana klasöre ayrılır. Kural: **backend, frontend'i hiç import etmez.**

```
otizm_destek/
├── lib/
│   ├── main.dart            Giriş noktası
│   ├── backend/             Veri ve iş mantığı — arayüz kodu yok
│   └── frontend/            Ekranlar ve görünüm — veri katmanını yalnızca backend/state üzerinden kullanır
├── test/
│   ├── backend/             İş kuralı testleri
│   └── frontend/            Uygulama akışı testleri
├── firebase/                Firestore güvenlik kuralları ve indeksler
├── firebase.json            Firebase CLI ayarı
└── android/ ios/ ...        Platform dosyaları (Flutter üretir)
```

### `lib/backend/` — veri ve iş mantığı

```
backend/
├── config/          AppConfig: demo mu Firebase mi, PIN ve kod uzunlukları
├── models/          ParentUser, ChildProfile, ChildSettings, ChildStatus, ScheduleItem, ...
├── repositories/    Soyut sözleşmeler ("ne yapılabilir") + hangi uygulamanın kullanılacağı
├── mock/            Bellek içi demo uygulaması
├── firebase/        Firebase Auth + Firestore uygulaması
├── local/           Yalnızca bu cihaza ait ayarlar (mod, eşleşme, PIN, kullanım süresi)
├── state/           Riverpod: oturum, cihaz modu, eşleşme ve ekranların dinlediği canlı veriler
├── logic/           Saf kurallar: ekran süresi, eşleştirme oyunu, rapor hesapları
├── services/        Konum ve sesli okuma (şimdilik sahte)
└── utils/           Hata tipi, kimlik üretici
```

### `lib/frontend/` — ekranlar ve görünüm

```
frontend/
├── app.dart         MaterialApp
├── router.dart      Tüm sayfalar ve cihaz moduna göre yönlendirme kuralları
├── routes.dart      Adres sabitleri
├── theme/           Renkler, ebeveyn ve çocuk temaları, ölçüler (AppSpacing, AppRadius, ChildUi)
├── widgets/         Ortak bileşenler (widgets.dart ile tek satırda içe aktarılır)
├── utils/           Zaman biçimlendirme
└── screens/
    ├── welcome/     "Bu cihazı kim kullanacak?"
    ├── auth/        Ebeveyn giriş / kayıt
    ├── pairing/     Çocuk cihazını profile bağlama
    ├── parent/      Ebeveyn modu ekranları (+ widgets/)
    └── child/       Çocuk modu
        ├── child_home_screen.dart
        ├── shell/        Ortak kabuk: tema, ekran süresi, konum, sakinleşme butonu, mola ekranı
        ├── activities/   Program, konuşma kartları, duygular, eşleştirme, sakinleşme
        └── widgets/      Çocuk arayüz kiti (child_widgets.dart)
```

### Katmanlar nasıl konuşur?

```
Ekran (frontend/screens)
   │  ref.watch(...) / ref.read(...)
   ▼
Durum (backend/state)            ← oturum, mod, eşleşme, canlı veri akışları
   │
   ▼
Repository arayüzü (backend/repositories)
   │
   ├── backend/mock       (varsayılan)
   └── backend/firebase   (--dart-define=BACKEND=firebase)
```

Ekranlar hiçbir zaman doğrudan Firebase'e dokunmaz. Hangi veri katmanının kullanılacağına yalnızca
[repository_providers.dart](lib/backend/repositories/repository_providers.dart) karar verir;
bu sayede testler ve demo Firebase olmadan çalışır.

### Yönlendirme

[router.dart](lib/frontend/router.dart) cihaz moduna göre kullanıcının nerede olabileceğine karar verir:

| Cihaz modu | Koşul | Gidilen yer |
| --- | --- | --- |
| Seçilmedi | — | `/welcome` |
| Ebeveyn | Giriş yok | `/login` |
| Ebeveyn | Giriş var | `/parent/...` |
| Çocuk | Eşleşme yok | `/pair` |
| Çocuk | Eşleşmiş | `/child/...` |

## Frontend temeli

### Tasarım ölçüleri

Sayılar ekranlara tek tek yazılmaz; [ui_constants.dart](lib/frontend/theme/ui_constants.dart) kullanılır:

| Sınıf | İçerik |
| --- | --- |
| `AppSpacing` | `xs 4 · sm 8 · md 16 · lg 24 · xl 32` |
| `AppRadius` | `sm 12 · md 20 · lg 28` |
| `ChildUi` | en küçük dokunma alanı (64), ana ekranda en fazla kart (6), çıkış basılı tutma süresi, nefes döngüsü |

### Ortak bileşenler

| Bileşen | Nerede | Ne için |
| --- | --- | --- |
| `AsyncValueView` | `widgets/` | Yükleniyor / hata / veri durumları |
| `EmptyState` | `widgets/` | Boş liste mesajı |
| `PrimaryButton` | `widgets/` | Form butonu (yükleniyor göstergeli) |
| `ErrorText` | `widgets/` | Form hata mesajı |
| `SectionHeader` | `widgets/` | Bölüm başlığı |
| `PinPad`, `showParentPinDialog` | `widgets/` | PIN girişi ve ebeveyn doğrulaması |
| `StatCard`, `NavTile`, `ChildStatusLine` | `screens/parent/widgets/` | Rapor kartı, menü satırı, canlı durum |
| `ChildPage` | `screens/child/widgets/` | Her etkinlik ekranının iskeleti (başlık, ana ekran butonu, izleme) |
| `BigCardButton` | `screens/child/widgets/` | Büyük resimli kart |
| `ChildButton` | `screens/child/widgets/` | Geniş eylem butonu (`secondary` = dolgusuz) |
| `ChildMessage` | `screens/child/widgets/` | "Oyun bitti", "Mola zamanı" gibi durum ekranları |
| `HoldToExitButton` | `screens/child/widgets/` | 3 sn basılı tutma + PIN ile çıkış |

### Çocuk arayüzü tasarım ilkeleri

| İlke | Uygulama |
| --- | --- |
| Sakin renkler | [app_colors.dart](lib/frontend/theme/app_colors.dart): pastel palet, kırmızı yok |
| Az uyarıcı | [app_theme.dart](lib/frontend/theme/app_theme.dart): dokunma dalgası kapalı; ebeveyn animasyonları kapatabilir |
| Büyük dokunma alanı | `ChildUi.minTouchSize = 64` |
| Az seçenek | Ana ekranda en fazla 6 kart; her durum ekranında tek belirgin buton |
| Öngörülebilirlik | `ChildPage` ile sabit başlık/geri yeri, "Şimdi → Sonra", her etkinliğin sabit rengi |
| Ceza yok | Eşleştirmede yanlış cevapta "Tekrar deneyelim", hata sesi yok |
| Kontrollü çıkış | 3 sn basılı tutma + PIN; geri tuşu ana ekranda devre dışı |

### Yeni bir çocuk etkinliği eklemek

1. [activity_type.dart](lib/backend/models/activity_type.dart) içindeki `ActivityType`'a değer ekle.
2. `lib/frontend/screens/child/activities/` altında `ChildPage` kullanan ekranı yaz.
3. [router.dart](lib/frontend/router.dart) içindeki `_activityScreen` eşlemesine ekle.
4. [activity_style.dart](lib/frontend/screens/child/widgets/activity_style.dart)'ta rengini ver.

## Firebase

Proje kurulu ve bağlı:

| | |
| --- | --- |
| Proje | `otizm-destek` ([konsol](https://console.firebase.google.com/project/otizm-destek/overview)), ücretsiz Spark planı |
| Giriş yöntemleri | E-posta/Şifre (ebeveyn), Anonim (çocuk cihazı) |
| Firestore | `eur3` (Avrupa) |
| Uygulamalar | Android `com.ornek.otizm_destek`, iOS `com.ornek.otizmDestek` |

Güvenlik kuralları değişince yeniden yüklemek için:

```bash
firebase deploy --only firestore --project otizm-destek
```

### Sıfırdan kurulum (başka bir Firebase projesi için)

1. [Firebase konsolunda](https://console.firebase.google.com) bir proje oluştur.
2. **Authentication → Sign-in method** altında **E-posta/Şifre** ve **Anonim** girişi aç
   (çocuk cihazları anonim oturumla bağlanır).
3. **Firestore Database** oluştur (bölge: `eur3` veya `europe-west1`).
4. Proje klasöründe:

   ```bash
   firebase login
   flutterfire configure --project=<proje-id> --platforms=android,ios \
     --out=lib/backend/firebase/firebase_options.dart
   firebase deploy --only firestore --project <proje-id>
   ```

### Firestore yapısı ve güvenlik

```
parents/{uid}
pairingCodes/{code}          { childId, parentId }
children/{childId}           profil + ayarlar
  devices/{deviceUid}        eşleşmiş çocuk cihazları
  live/status                anlık durum (etkinlik, konum, yıldız)
  schedule/{itemId}          görsel program adımları
  sessions/{id}              etkinlik oturumları
  emotions/{id}              duygu günlüğü
```

[firebase/firestore.rules](firebase/firestore.rules) bir çocuğun verisini yalnızca `parentIds`
listesindeki ebeveynlere ve o çocuğa eşleşmiş cihazlara açar. Çocuk cihazı eşleştirme kodunu
girdiğinde anonim oturum açar ve `devices/{uid}` belgesine kendini kaydeder; kural bu kaydı
yalnızca kod doğruysa kabul eder. Çocuk cihazı programda sadece "tamamlandı" alanını değiştirebilir.

## Sonraki adımlar

`TODO(...)` yorumları kodda ilgili yerleri işaretler (`TODO(konum)`, `TODO(ses)`, `TODO(bildirim)`...).

1. İki gerçek cihazla uçtan uca dene (Firebase bağlı, güvenlik kuralları test edildi)
2. Gerçek konum (`geolocator`) ve harita (`google_maps_flutter`), güvenli bölgeler
3. Sesli okuma (`flutter_tts`, tr-TR)
4. Bildirimler (FCM): güvenli bölge, sakinleşme köşesi, SOS
5. Sosyal hikayeler, ses-kelime oyunu, rapor grafikleri
