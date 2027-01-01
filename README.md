# Autism Support

Otizmli çocuklar ve aileleri için Flutter ile geliştirilen bitirme projesi (iOS).
Tek uygulama iki modda çalışır; aynı telefonda iki mod arasında geçilebilir ya da
çocuğa ayrı bir cihaz verilebilir.

## Özellikler

**Ebeveyn modu** — alt menü: Ana Sayfa · Konum · Telsiz · Ayarlar

| Özellik | Açıklama |
| --- | --- |
| Face ID ile giriş | Şifreyle giriş + Face ID; sonraki açılışlarda yalnızca Face ID. Face ID yoksa PIN. 2 dk'dan uzun arka planda kalınca veya cihaz türü değişince yeniden kilitlenir. Çıkış yapılınca telefondaki çocuk eşleşmesi silinir. |
| Çocuğun telefonunu bağlama | "Cihaz eşleştir": 10 dakika geçerli, tek kullanımlık kod. Çocuğun telefonu kodu girince iki ekranda aynı sayı çıkar, ebeveyn onaylar; bağlı telefon buradan kaldırılabilir |
| Canlı durum | Çocuk şu an hangi bölümde, en son ne zaman görüldü, yıldızları |
| Çocuk moduna geç | Ana sayfadaki anahtar: telefon çocuk moduna geçer, ebeveyn alanı kilitlenir |
| Acil yardım | Çocuk "Yardım"a basınca bildirim + büyük uyarı; "Gördüm, geliyorum" çocuğun bütün ekranlarında "Ailen geliyor" olarak görünür. Çocuk iptal ederse uyarı kapanır ve "yanlışlıkla bastı" yazar |
| Yardım bildirimi | İlk girişte nedeni anlatılıp bildirim izni istenir; kapalıysa ana sayfada uyarı kartı durur |
| Yardım numarası | Ana sayfadan veya Ayarlar'dan girilir; çağrı internetsizlikten gidemezse ya da 1 dakika cevapsız kalırsa çocuğun ekranında "Aileni ara" düğmesi bu numarayı arar |
| Telsiz | Canlı bas-konuş (WebRTC): ebeveyn ve çocuk Telsiz ekranındayken basılı tutup konuşur; bağlantı 20 saniyede kurulamazsa ekranda yazar ve deneme sürer; çocuk telsize gelince ebeveyne bildirim, ebeveyn telsizdeyken çocuğun ekranında "Ailen telsizde" şeridi |
| Konum | Uygulama içinde Apple haritası: çocuğun yeri ve adresi, siz bakarken canlı yenilenir; arabayla/yürüyerek adım adım yol tarifi; kayıtlı yerler (ev, okul): çıkınca/girince haber, istenirse dışarıdayken oyun-video-sohbet kilidi; son hareketler |
| Çocuk profili | Ad, yaş, resim ve ilgi alanları sonradan düzenlenir. Yaklaşık 170 ilgi alanı kaydırılarak veya aranarak seçilir, listede olmayan yazılıp eklenir; Aynısını Bul oyunu bu resimleri sorar |
| Formlar | Geçersiz karakter hiç yazılmaz (ad, telefon, e-posta, program adı); Kaydet yalnızca değişiklik varsa açılır, kaydetmeden çıkarken sorulur |
| Kısıtlamalar, program, raporlar | Ekran süresi (yalnızca Oyunlar, Videolar ve Konuşalım sayılır; her çocuk için ayrı), kullanım saatleri, açık bölümler, zorluk, "Sesler" (Bulut, yönergeler ve videolar susar, Kartlar konuşur); resimli günlük program; 7 günlük rapor ve duygu günlüğü |

**Çocuk modu** — her ekranın altında aynı yerde **Yardım** düğmesi

| Bölüm | Açıklama |
| --- | --- |
| Modunu seç | Ana ekranda Bulut "Bugün nasıl hissediyorsun?" diye sorar; seçilen duygu sohbeti başlatır ve ebeveyn raporuna yazılır |
| Konuşalım (Bulut) | Sesli sohbet arkadaşı: yavaş, yumuşak ses (İngilizcede adı Cloudy); konuşamayan çocuklar için resimli cevaplar; birlikte nefes egzersizi |
| Oyunlar | Aynısını Bul, Renkler, Duygular, Sayalım, Sırala, Hafıza — yanlışta ceza yok |
| Videolar | 5 eğitici video: el yıkama, diş fırçalama, duygular, nefes, selamlaşma |
| Günüm, Kartlar, Telsiz | Görsel program, konuşma kartları (AAC), ailesiyle canlı bas-konuş |
| Sakinleş (Bulut) | Bulut kendisi konuşmaya başlar, çocuğu dinler ve cevabına göre sürdürür: nefes, seçimlerine göre değişen üç masal, renk bulma, hayvanlar, sayma. Çevresindeki ışık konuşurken dalgalanır, dinlerken çocuğun sesiyle büyür. Çocuk susarsa masal anlatır, sonra sessizce nefes alır; Bulut'a dokununca hemen susar. Yardımdan gelindiyse "Ailen gelene kadar" oyalar |
| Kapalı bölüm | Ebeveynin kapattığı bölümü Bulut önermez, adresle de açılmaz. Telsiz kapalıyken bile aile çağırınca ve Yardım'dan açılır |
| Mola ekranı | Süre dolunca veya saat dışında çıkar; Günüm, Kartlar, Telsiz, Sakinleş ve Yardım burada da açıktır |
| Yardım | Çağrı internet yokken telefonda bekler, bağlantı gelince kendiliğinden gider. 5 dakika içinde tekrar girmek ikinci alarm göndermez |
| Ebeveyn | Küçük düğme; ebeveynin telefonunda Face ID, çocuğun kendi telefonunda kurulumda belirlenen çıkış PIN'i ile ebeveyn moduna döner |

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
"Autism Support (Firebase)" ve "Autism Support (Demo verisi)".

Demo modunda uygulama her açılışta aynı örnek veriyle başlar:

| | |
| --- | --- |
| Ebeveyn girişi | `demo@otizm.app` / `123456` |
| Çocuk cihazı eşleştirme kodu | `123456` |
| Ebeveyn PIN'i | Hazır PIN yoktur: bu telefonda ilk girişten sonra siz belirlersiniz |

**Simülatörde Face ID:** Simulator menüsünden **Features → Face ID → Enrolled** seçin;
uygulama Face ID istediğinde **Features → Face ID → Matching Face** ile onaylayın
(**Non-matching Face** ile başarısız denemeyi görebilirsiniz).

**Ekran turu:** tüm ekranların görüntüsünü simülatörde otomatik almak için

```bash
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/screenshot_tour_test.dart -d <simülatör-kimliği>
```

Görüntüler `build/screenshots/` altına kaydedilir.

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
├── content/         Uygulamayla gelen içerik (eğitici videolar, iletişim kartları)
├── models/          ParentUser, ChildProfile, ChildStatus, VoiceMessage, EmergencyAlert, ...
├── repositories/    Soyut sözleşmeler + hangi uygulamanın kullanılacağı
├── mock/            Bellek içi demo uygulaması
├── firebase/        Firebase Auth + Firestore uygulaması
├── local/           Yalnızca bu cihaza ait ayarlar (eşleşme, Face ID tercihi, süre, dil)
├── state/           Riverpod: oturum, ebeveyn kilidi, mod geçişi, konum gönderme, canlı veri akışları
├── logic/           Saf kurallar (testli):
│   ├── companion_brain.dart   Konuşalım: Bulut'un sohbet kuralları ve nefes egzersizi
│   ├── calm_guide.dart        Sakinleş: hazır sahneler arasında cevaba göre ilerleme
│   ├── child_words.dart       İkisinin ortak sözcük tanıma kuralları
│   ├── games/                 6 oyunun kuralları
│   ├── screen_time_policy.dart, help_call_policy.dart, report_summary.dart
├── services/        Cihaz servisleri (arayüz + cihaz uygulaması + test sahtesi):
│                    Face ID, sakin sesli okuma, konuşma tanıma, ses kaydı/çalma,
│                    canlı telsiz (WebRTC), bildirim, konum, telefonla arama
└── utils/           Hata tipi, kimlik üretici
```

### `lib/frontend/` — ekranlar ve görünüm

```
frontend/
├── app.dart, router.dart, routes.dart
├── theme/           Renkler, ebeveyn ve çocuk temaları, ölçüler
├── widgets/         İki modun ortak bileşenleri (widgets.dart hepsini dışa verir), telsiz ve sesli mesaj
├── utils/           Zaman ve uzaklık biçimlendirme, sesli yol tarifini açma
└── screens/
    ├── entry/       Çocuk / ebeveyn seçimi (ilk ekran), giriş, kayıt, şifre sıfırlama, eşleştirme
    ├── parent/      Kabuk (alt menü), kilit, telsiz, raporlar, kısıtlamalar, program
    │   ├── child_form/   Çocuk ekleme ve profil düzenleme, ilgi alanları
    │   ├── home/         Ana sayfa
    │   ├── location/     Konum sekmesi, kayıtlı yerler, yol tarifi
    │   ├── settings/     Ayarlar, Bilgilerimi güncelle ve formları
    │   └── widgets/      Birden çok ekranın kullandığı parçalar (acil uyarı, dinleyiciler, eşleştirme…)
    └── child/       Kabuk (tema, süre, Yardım çubuğu), ana ekran ve bölümlerin ekranları
        ├── calm/         Sakinleş: konuşan, dinleyen Bulut ve ışığı
        ├── companion/    Bulut ile sesli sohbet
        ├── games/        Oyun listesi ve 3 oyun görünümü (seçmeli, sırala, hafıza)
        └── widgets/      Çocuk arayüz kiti (ChildPage, ChildDock, ChildButton…)

tools/videos/        Eğitici videoları üreten betik
integration_test/    Simülatörde ekran turu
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

Ekranlar hiçbir zaman doğrudan Firebase'e dokunmaz: canlı veriyi `backend/state` içindeki
sağlayıcılardan okur, değişikliği repository arayüzüyle yazar. Hangi veri katmanının kullanılacağına yalnızca
[repository_providers.dart](lib/backend/repositories/repository_providers.dart) karar verir;
bu sayede testler ve demo Firebase olmadan çalışır.

### Metinler ve dil

Yeni metinler baştan iki dilde yazılır: [app_tr.arb](lib/l10n/app_tr.arb) (asıl) ve
[app_en.arb](lib/l10n/app_en.arb). Metin ekledikten sonra `flutter gen-l10n` çalıştırın.

- Ekranlarda `context.strings.cancel`, ekranı olmayan yerlerde `ref.read(stringsProvider).cancel`
- Dil [language.dart](lib/backend/local/language.dart) içindeki `languageProvider`'dadır; Bulut'un sesi ve dinlemesi de ona uyar
- `language_test.dart` her metnin iki dilde de bulunduğunu denetler

Uygulama **İngilizce açılır**; Türkçe, ilk ekrandan veya Ayarlar → Dil'den seçilir ve o telefonda
kalır. ARB dışında iki dilde duran içerik: Sakinleş'in sahneleri (`calm_scenes_tr/en.dart`), çocuğun
sözlerini tanıyan sözcükler (`child_words_tr/en.dart`), videolar (`assets/videos/tr`, `en`) ve iPhone'un
izin yazıları (`Info.plist`, `tr.lproj/InfoPlist.strings`). `english_test.dart` ekranları İngilizce
açar ve Türkçe yazı kalırsa düşer. Testlerin çoğu Türkçe metinlerle yazılmıştır.

### Yönlendirme

Uygulama her açıldığında "Çocuk mu, ebeveyn mi?" diye sorar; seçim saklanmaz. Çocuk doğrudan
girer: kendi telefonunda eşleşmeyle, ebeveynin telefonunda onun açık oturumuyla. Ebeveyn bir kez
giriş yaptıktan sonra Face ID veya PIN yeter; çocuğun kendi telefonunda yalnızca PIN geçer.
[router.dart](lib/frontend/router.dart) seçime göre kullanıcının nerede olabileceğine karar verir:

| Seçim | Koşul | Gidilen yer |
| --- | --- | --- |
| Henüz yok (her açılış) | | `/welcome` |
| Ebeveyn | Giriş yok | `/login`: e-posta + şifre, telefon + SMS kodu, kayıt, şifre yenileme |
| Ebeveyn | Giriş var, kilitli | `/parent-lock` (Face ID / PIN; ikisi de yoksa yeniden giriş, oturum kapanmaz) |
| Ebeveyn | Kilit açık | `/parent`, `/parent/location`, `/parent/walkie`, `/parent/settings` |
| Çocuk | Eşleşme yok | `/pair` |
| Çocuk | Eşleşmiş | `/child/...` |

## Frontend temeli

### Tasarım ölçüleri

Sayılar ekranlara tek tek yazılmaz; [ui_constants.dart](lib/frontend/theme/ui_constants.dart) kullanılır:

| Sınıf | İçerik |
| --- | --- |
| `AppSpacing` | `xs 4 · sm 8 · md 16 · lg 24 · xl 32` |
| `AppRadius` | `sm 12 · md 16 · lg 24 · xl 32` |
| `ChildUi` | en küçük dokunma alanı (64), ana ekranda en fazla kart (6), alt çubuk yüksekliği, nefes döngüsü |

**Tasarım dili.** Ebeveyn tarafı "sakin kontrol": açık gri zemin, beyaz ince kenarlı kartlar,
tek vurgu rengi (indigo), net başlık hiyerarşisi, alt menü. Çocuk tarafı "yumuşak ve
öngörülebilir": sıcak krem zemin, düşük doygunluklu pastel kartlar, büyük emoji, her ekranın
altında aynı yerde Yardım düğmesi. Bulut, uygulamanın kodla çizilmiş sakin karakteridir.

### Ortak bileşenler

| Bileşen | Nerede | Ne için |
| --- | --- | --- |
| `AsyncValueView` | `widgets/` | Yükleniyor / hata / veri durumları |
| `EmptyState` | `widgets/` | Boş liste mesajı |
| `PrimaryButton` | `widgets/` | Form butonu (yükleniyor göstergeli) |
| `ErrorText` | `widgets/` | Form hata mesajı |
| `FormSubmit` | `widgets/form_submit.dart` | Formların ortak davranışı: bekleme göstergesi, hata, zaman aşımı |
| `SaveBar`, `UnsavedGuard` | `widgets/save_bar.dart` | Alttaki Kaydet düğmesi; kaydetmeden çıkma sorusu |
| `Typing`, `PhoneField`, `EmojiField` | `widgets/` | Alan türüne göre yazılabilecek karakterler (kurallar: `backend/logic/typing_rules.dart`) |
| `SectionHeader` | `widgets/` | Bölüm başlığı |
| `PinPad`, `showParentPinDialog` | `widgets/` | PIN girişi ve ebeveyn doğrulaması |
| `AppCard`, `AvatarBadge`, `StatusPill` | `widgets/` | Kart yüzeyi, emoji avatar, durum etiketi |
| `BigCode`, `CopyButton` | `widgets/` | Başka telefona taşınacak kod ve "Kopyala" düğmesi |
| `PinEntry`, `NewPinEntry`, `confirmAccount` | `widgets/` | PIN sorma, yeni PIN belirleme, "PIN'imi unuttum" için hesap şifresiyle onay |
| `verifyParent` | `widgets/` | Önce Face ID (yalnızca ebeveynin kendi telefonunda), olmazsa PIN |
| `LiveWalkie`, `LiveTalkButton` | `widgets/live_walkie.dart` | Canlı telsiz bağlantısı ve bas-konuş düğmesi (ebeveyn ve çocuk ortak) |
| `TalkButtonFace` | `widgets/talk_button.dart` | İki bas-konuş düğmesinin ortak görünümü |
| `PushToTalkButton`, `VoiceMessageBubble` | `widgets/voice_message.dart` | Sesli mesaj kaydı ve dinleme (Mesajlar bölümü için) |
| `StatCard`, `ChildPresencePill` | `screens/parent/widgets/` | Rapor kartı, canlı durum |
| `ChildPage` | `screens/child/widgets/` | Her çocuk ekranının iskeleti (geri, başlık, izleme) |
| `BulutCharacter` | `widgets/` | Yüz ifadeli, nefes alabilen Bulut |
| `ChildDock` | `screens/child/widgets/` | Alttaki Yardım çubuğu |
| `BigCardButton`, `ChildButton`, `ChildMessage` | `screens/child/widgets/` | Büyük kart, geniş buton, durum ekranı |
| `ParentSwitchButton` | `screens/child/widgets/` | Face ID ile ebeveyn moduna dönüş |

### Çocuk arayüzü tasarım ilkeleri

| İlke | Uygulama |
| --- | --- |
| Sakin renkler | [app_colors.dart](lib/frontend/theme/app_colors.dart): pastel palet, kırmızı yok |
| Az uyarıcı | [app_theme.dart](lib/frontend/theme/app_theme.dart): dokunma dalgası kapalı; ebeveyn animasyonları kapatabilir |
| Büyük dokunma alanı | `ChildUi.minTouchSize = 64` |
| Az seçenek | Ana ekranda en fazla 6 kart; her durum ekranında tek belirgin buton |
| Öngörülebilirlik | `ChildPage` ile sabit başlık/geri yeri, "Şimdi → Sonra", her etkinliğin sabit rengi |
| Ceza yok | Eşleştirmede yanlış cevapta "Tekrar deneyelim", hata sesi yok |
| Kontrollü çıkış | "Ebeveyn" düğmesi Face ID (yoksa PIN) ister; geri tuşu ana ekranda devre dışı |
| Sakin ses | Bulut ve yönergeler normalden yavaş, hafif düşük perdeli, cümle arası duraklamalı ses |
| Konuşmadan iletişim | Bulut ile sohbette resimli hazır cevaplar; Kartlar bölümü (AAC) |
| Her zaman yardım | Yardım düğmesi mola ekranı dahil her ekranda |

### Yeni bir çocuk bölümü eklemek

1. [activity_type.dart](lib/backend/models/activity_type.dart) içindeki `ActivityType`'a değer ekle
   (ana ekranda görünecekse `homeTiles`'a da).
2. `lib/frontend/screens/child/` altında `ChildPage.activity(...)` kullanan ekranı yaz.
3. [router.dart](lib/frontend/router.dart) içinde `/child` altına rotasını ekle.
4. [activity_style.dart](lib/frontend/screens/child/widgets/activity_style.dart)'ta rengini ve açıklamasını ver.

### Eğitici videoları yeniden üretmek

```bash
python3 tools/videos/generate_videos.py          # hepsi
python3 tools/videos/generate_videos.py en       # yalnızca bir dil
python3 tools/videos/generate_videos.py en nefes # yalnızca biri
```

macOS `say` (Türkçe "Yelda", İngilizce "Samantha" sesi), ffmpeg ve Pillow gerekir. Senaryolar betiğin içindedir;
çıktı `assets/videos/<dil>/` altına yazılır. Süre değişirse
[video_catalog.dart](lib/backend/content/video_catalog.dart) güncellenir.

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

Kurallar canlıya hemen geçer; önce sahte sunucuda deneyin (Java gerekir):

```bash
firebase emulators:exec --only firestore --project demo-kurallar \
  "python3 firebase/test/kural_testi.py"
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
pairingCodes/{code}          { childId, parentId, createdAt, usedBy }
children/{childId}           profil + ayarlar + yardım numarası (helpPhone)
  devices/{deviceUid}        çocuğun telefonları { code, pairedAt, approved, check }
  live/status                anlık durum (etkinlik, konum, yıldız)
  schedule/{itemId}          görsel program adımları
  sessions/{id}              etkinlik oturumları
  emotions/{id}              duygu günlüğü
  walkie/{id}                sesli mesaj (ses belgenin içinde, en fazla ~400 KB)
  walkieLive/channel         canlı telsiz: kim burada (nabız), WebRTC teklif/cevap
    parentCandidates/{id}    ebeveynin bağlantı adayları
    childCandidates/{id}     çocuğun bağlantı adayları
  alerts/{id}                acil yardım çağrısı (active → acknowledged / cancelled)
```

[firebase/firestore.rules](firebase/firestore.rules) bir çocuğun verisini yalnızca `parentIds`
listesindeki ebeveynlere ve ebeveynin onayladığı çocuk telefonlarına açar. Çocuğun telefonu
eşleştirme kodunu girdiğinde anonim oturum açar ve `devices/{uid}` belgesine onaysız bir istek
yazar. Kural isteği yalnızca kod taze (10 dakika) ve kullanılmamışsa kabul eder; telefon, ebeveyn
onaylayana kadar hiçbir veriyi göremez. Çocuk telefonu programda sadece "tamamlandı" alanını
değiştirebilir, ayarları ve ebeveynin yazdıklarını değiştiremez. Yazılan her alanın adı, türü ve
boyutu da denetlenir; okunamayan bir kayıt uygulamayı kilitlemez, atlanır.

## Bilinen sınırlar

| Konu | Durum | Çözüm |
| --- | --- | --- |
| Uygulama kapalıyken bildirim | Yardım çağrısı ve telsiz bildirimleri ebeveyn uygulaması açıkken / arka plandayken gelir | FCM + Cloud Functions (Firebase Blaze planı) ve Apple Developer hesabı ile APNs |
| "Aileni ara" | Simülatörde arama yapılamaz: düğme numarayı ekrana yazar. Gerçek iPhone'da henüz denenmedi. Yalnızca Türkiye cep numaraları kabul edilir | Gerçek iPhone'da deneme |
| Konum | Çocuk modu açıkken konum sürekli izlenir ve 10 m hareketle, en sık 5 saniyede bir gönderilir (`LocationReporter`). Çocuğun kendi telefonunda arka planda da sürer; iPhone mavi konum işaretini gösterir ve pil daha çok harcanır. Uygulama kaydırılıp kapatılırsa konum durur. Yerden çıkış, giriş ve 100 m hareket `PlaceTracker` ile çocuğun telefonunda hesaplanır, `live/status` içindeki `placeEvents` ile ebeveyne gider. Ebeveyn uygulaması tamamen kapalıyken bildirim gelmez (ücretsiz plan); açılınca "Siz yokken" kartında görünür. Harita, adres, arama ve yol Swift tarafında MapKit'ten gelir (`ios/Runner/NativeMap.swift`), anahtar ve ücret gerekmez. Gerçek iPhone'da henüz denenmedi | Gerçek iPhone'da uzun süreli deneme |
| Sakinleş'teki Bulut | Hazır içeriklidir: her cümle `backend/content/calm_scenes.dart` içinde yazar, yeni masal oraya eklenir. Mikrofon izni ekran açılınca değil, çocuk "Konuşmak için dokun"a basınca istenir; izin bir kez verilince Bulut kendiliğinden dinler. Simülatör konuşmayı telefonda çeviremediği için orada resimlere dokunulur. İçerik şimdilik yalnızca Türkçe; gerçek iPhone'da sesle denenmedi | Yeni masallar, İngilizce sahneler |
| Bulut'un sohbeti | Kural tabanlı; anahtar sözcüklerle anlar. Ses yalnızca telefonda yazıya çevrilir; bunu desteklemeyen telefonda mikrofon kalkar, çocuk resimlerle konuşur | İleride serbest sohbet, sunucu üzerinden (çocuk verisi gizliliği değerlendirilerek) |
| Canlı telsiz | Yalnızca iki taraf da Telsiz ekranındayken bağlanır (iOS ses oturumu başka bölümlerle çakışmasın diye); aynı telefon modunda kullanılamaz. Yalnızca STUN var, TURN sunucusu yok: bazı kısıtlı ağlarda (ör. kurumsal Wi-Fi) bağlantı kurulamayabilir | Kendi TURN sunucusu (ör. coturn) veya ücretli bir TURN hizmeti |

## Sonraki adımlar

`TODO(...)` yorumları kodda ilgili yerleri işaretler (`TODO(konum)`, `TODO(ses)`, `TODO(içerik)`...).

1. İki simülatörle uçtan uca dene: biri ebeveyn, biri çocuk (Firebase ile)
2. Konumu gerçek iPhone'da dene (arka plan, pil)
3. Uygulama kapalıyken bildirim (FCM)
4. Sosyal hikayeler, ses-kelime oyunu, rapor grafikleri
5. Ebeveynin kendi fotoğraflarıyla konuşma kartı ve program adımı eklemesi
