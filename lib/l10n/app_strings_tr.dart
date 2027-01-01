// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppStringsTr extends AppStrings {
  AppStringsTr([String locale = 'tr']) : super(locale);

  @override
  String get cancel => 'Vazgeç';

  @override
  String get copy => 'Kopyala';

  @override
  String get copied => 'Kopyalandı';

  @override
  String get password => 'Şifre';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String get saveFailed => 'Kaydedilemedi. İnternet bağlantınızı kontrol edin.';

  @override
  String get loadFailed =>
      'Bilgiler alınamadı. İnternet bağlantınızı kontrol edin.';

  @override
  String get whoWillUse => 'Kim kullanacak?';

  @override
  String get child => 'Çocuk';

  @override
  String get childCardDetail => 'Oyunlar, kartlar ve Yardım';

  @override
  String get parent => 'Ebeveyn';

  @override
  String get parentCardSignIn => 'Giriş yapın veya hesap oluşturun';

  @override
  String get parentCardUnlock => 'Face ID veya PIN ile açılır';

  @override
  String get parentCardPin => 'PIN ile açılır';

  @override
  String get whichChild => 'Hangi çocuk kullanacak?';

  @override
  String get childNeedsParent =>
      'Önce ebeveyn giriş yapmalı. Ebeveyn bölümünü seçip giriş yapın.';

  @override
  String get noChildYet =>
      'Henüz çocuk eklenmemiş. Ebeveyn bölümünü seçip çocuğunuzu ekleyin.';

  @override
  String get onePhoneHint =>
      'Tek telefon kullanıyorsanız kod gerekmez: geri dönüp Ebeveyn bölümünden giriş yapın.';

  @override
  String get usePassword => 'Şifreyle gir';

  @override
  String get accountField => 'E-posta veya telefon';

  @override
  String get accountInvalid =>
      'E-posta adresinizi veya cep telefonunuzu yazın.';

  @override
  String get signIn => 'Giriş yap';

  @override
  String get signUpPrompt => 'Hesabınız yok mu? Kayıt olun';

  @override
  String get signInAgain =>
      'Güvenliğiniz için yeniden giriş yapın. Ardından bu telefon için bir PIN belirleyeceksiniz.';

  @override
  String get passwordMissing => 'Şifrenizi yazın.';

  @override
  String get sendCode => 'Kod gönder';

  @override
  String get smsInsteadOfPassword =>
      'Telefonla girerken şifre gerekmez; numaranıza 6 haneli bir kod göndeririz.';

  @override
  String codeSentTo(String destination) {
    return 'Kayıtlıysa 6 haneli bir kod gönderdik: $destination. Kod 10 dakika geçerlidir.';
  }

  @override
  String get codeMissing => 'Size gönderilen 6 haneli kodu girin.';

  @override
  String get resend => 'Tekrar gönder';

  @override
  String resendIn(String time) {
    return 'Tekrar gönder ($time)';
  }

  @override
  String get changeAccount => 'Başka bir e-posta veya telefon yaz';

  @override
  String get forgotPassword => 'Şifremi unuttum';

  @override
  String get forgotPasswordIntro =>
      'E-postanıza bir bağlantı ya da telefonunuza 6 haneli bir kod göndeririz.';

  @override
  String get send => 'Gönder';

  @override
  String resetLinkSent(String destination) {
    return 'Kayıtlıysa $destination adresine bir e-posta gönderdik.';
  }

  @override
  String get resetLinkSteps =>
      'E-postadaki bağlantıya dokunun, açılan sayfada yeni şifrenizi yazın. Sonra buraya dönüp yeni şifrenizle giriş yapın.\n\nE-posta gelmediyse istenmeyen (spam) klasörüne bakın.';

  @override
  String get backToSignIn => 'Girişe dön';

  @override
  String get newPassword => 'Yeni şifre';

  @override
  String get newPasswordAgain => 'Yeni şifre (tekrar)';

  @override
  String get passwordRule => 'En az 8 karakter; en az bir harf ve bir rakam';

  @override
  String get passwordsDiffer => 'Şifreler aynı değil.';

  @override
  String get changePassword => 'Şifreyi değiştir';

  @override
  String get passwordChanged => 'Şifreniz değiştirildi';

  @override
  String get passwordChangedDetail => 'Yeni şifrenizle giriş yapabilirsiniz.';

  @override
  String get neverShareCode =>
      'Güvenliğiniz için kodu kimseyle paylaşmayın; biz hiçbir zaman kodunuzu sormayız.';

  @override
  String get useAnotherAccount => 'Başka hesapla giriş yap';

  @override
  String get useAnotherAccountTitle => 'Başka hesapla giriş yapılsın mı?';

  @override
  String get useAnotherAccountMessage =>
      'Bu hesaptan çıkış yapılır ve giriş ekranı açılır.';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String get save => 'Kaydet';

  @override
  String get sectionsTitle => 'Çocuğunuz hangi bölümleri kullanabilsin?';

  @override
  String get sectionOpen => 'Açık';

  @override
  String get sectionClosed => 'Kapalı · çocuk ekranında görünmez';

  @override
  String get walkieClosed =>
      'Kapalı · yalnızca siz çağırınca ve Yardım\'dan açılır';

  @override
  String get savedAllOpen => 'Kaydedildi. Bütün bölümler açık.';

  @override
  String savedClosed(String sections) {
    return 'Kaydedildi. Kapalı: $sections';
  }

  @override
  String get nothingChanged => 'Değişiklik yapınca Kaydet açılır.';

  @override
  String get pickTime => 'Saat seç';

  @override
  String get done => 'Tamam';

  @override
  String get clearTime => 'Saati kaldır';

  @override
  String get timeOptional => 'Saat (isteğe bağlı)';

  @override
  String get emoji => 'Emoji';

  @override
  String get emojiHint => 'Klavyenizden bir emoji yazın ya da aşağıdan seçin.';

  @override
  String get reportGames => 'Oyunlar tek tek';

  @override
  String get reportNoGames => 'Bu hafta kaydedilen oyun yok.';

  @override
  String get reportTimeline => 'Ne zaman ne yaptı?';

  @override
  String reportPlays(int count) {
    return '$count kez oynadı';
  }

  @override
  String reportCompleted(int count) {
    return '$count kez bitirdi';
  }

  @override
  String reportAnswers(int correct, int wrong) {
    return '$correct doğru, $wrong yanlış';
  }

  @override
  String reportPairs(int pairs, int tries) {
    return '$pairs eş, $tries denemede';
  }

  @override
  String get reportFinished => 'sonuna kadar oynadı';

  @override
  String get reportLeft => 'yarıda bıraktı';

  @override
  String reportStarted(String time) {
    return 'Başladı: $time';
  }

  @override
  String reportEnded(String time) {
    return 'Çıktı: $time';
  }

  @override
  String get reportMistakes => 'Yanlış yaptığı sorular';

  @override
  String reportMistake(String question, String picked, String expected) {
    return '$question → $picked seçti (doğrusu: $expected)';
  }

  @override
  String get reportNoMistakes => 'Hiç yanlış yapmadı';

  @override
  String get reportOldRecord => 'Eski kayıt: hangi oyun olduğu yazmıyor';

  @override
  String reportTimesMistaken(String mistake, int count) {
    return '$mistake · $count kez';
  }

  @override
  String get breakOutside =>
      'Şu an dışarıdasın.\nDönünce oyunlar yine açılacak.';

  @override
  String get routeTitle => 'Yol tarifi';

  @override
  String get routeDrive => 'Arabayla';

  @override
  String get routeWalk => 'Yürüyerek';

  @override
  String routeSummary(String distance, String arrival) {
    return '$distance · $arrival gibi varırsınız';
  }

  @override
  String get routeNoAccess =>
      'Yol tarifi için konumunuz gerekiyor. iPhone Ayarları\'nda Otizm Destek → Konum bölümünden \"Uygulamayı Kullanırken\"i seçin.';

  @override
  String get routeFailed =>
      'Yol tarifi alınamadı. İnterneti kontrol edip tekrar deneyin.';

  @override
  String routeNear(String name) {
    return '$name yakınınızda görünüyor.';
  }

  @override
  String routeNoChild(String name) {
    return '$name için konum henüz gelmedi.';
  }

  @override
  String get routeVoice => 'Apple Haritalar\'da sesli yol tarifi';

  @override
  String routeChildSeen(String name, String ago) {
    return '$name · konum $ago';
  }

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get openSettings => 'Ayarları aç';

  @override
  String get mapEnlarge => 'Haritayı büyüt';

  @override
  String atPlace(String place) {
    return '$place bölgesinde';
  }

  @override
  String get outsidePlaces => 'Kayıtlı yerlerin dışında';

  @override
  String get outsideLocked =>
      'Kayıtlı yerin dışında · oyun, video ve sohbet kilitli';

  @override
  String get placesTitle => 'Kayıtlı yerler';

  @override
  String get placesEmpty =>
      'Ev veya okul gibi yerleri kaydedin; çocuğunuz çıkınca haber alın, isterseniz dışarıdayken oyunları kilitleyin.';

  @override
  String get placesNeedLocation =>
      'Çocuğun telefonundan konum gelmediği için haber ve kilit şu an çalışmıyor.';

  @override
  String get placeAdd => 'Yer ekle';

  @override
  String get placeEdit => 'Yeri düzenle';

  @override
  String get placeDelete => 'Yeri sil';

  @override
  String placeDeleteAsk(String name) {
    return '\"$name\" silinsin mi?';
  }

  @override
  String get placeDeleteDetail => 'Bu yerle ilgili haber ve kilit de kalkar.';

  @override
  String get delete => 'Sil';

  @override
  String get placeName => 'Yerin adı';

  @override
  String get placeNameHint => 'Ev, okul, anneanne…';

  @override
  String get placeSearch => 'Adres veya yer ara';

  @override
  String get placeNotFound => 'Bu ada veya adrese uyan yer bulunamadı.';

  @override
  String get placeTapMap => 'Yeri değiştirmek için haritaya dokunun.';

  @override
  String get placeChildHere => 'Çocuğun yeri';

  @override
  String get placeMeHere => 'Benim yerim';

  @override
  String placeRadius(int radius) {
    return 'Alan: $radius m';
  }

  @override
  String get placeRadiusHint =>
      'Telefonun konumu şehirde 30–50 metre şaşabilir; küçük alan yanlış haber verebilir.';

  @override
  String get placeNotifyExit => 'Çıkınca haber ver';

  @override
  String get placeNotifyEnter => 'Girince haber ver';

  @override
  String get placeLock => 'Dışarıdayken uygulamayı kilitle';

  @override
  String get placeLockDetail =>
      'Oyunlar, videolar ve Bulut ile sohbet kapanır; dönünce kendiliğinden açılır. Yardım, Telsiz, Kartlar, Günüm ve Sakinleş hep açık kalır.';

  @override
  String placeSaved(String name) {
    return '$name kaydedildi';
  }

  @override
  String placeInfoRadius(int radius) {
    return '$radius m';
  }

  @override
  String get placeInfoExit => 'çıkınca haber';

  @override
  String get placeInfoEnter => 'girince haber';

  @override
  String get placeInfoLock => 'dışarıdayken kilitli';

  @override
  String get movesTitle => 'Son hareketler';

  @override
  String get movesEmpty => 'Henüz bir hareket yok.';

  @override
  String get moveNotice => 'Hareket edince haber ver';

  @override
  String get moveNoticeDetail =>
      'Kayıtlı yerlerin dışında 100 metreden fazla yer değiştirirse, en çok 10 dakikada bir. Uygulama ekrandayken gelmez.';

  @override
  String eventLeft(String place) {
    return '$place bölgesinden çıktı';
  }

  @override
  String eventEntered(String place) {
    return '$place bölgesine girdi';
  }

  @override
  String eventMoved(String distance) {
    return '$distance yer değiştirdi';
  }

  @override
  String eventTitle(String name, String event) {
    return '$name, $event';
  }

  @override
  String eventMovedTitle(String name) {
    return '$name hareket ediyor';
  }

  @override
  String get eventBody => 'Yerini Konum sekmesinde görebilirsiniz.';

  @override
  String get eventBodyLocked => 'Oyun, video ve sohbet dönene kadar kapandı.';

  @override
  String get seeLocation => 'Konuma bak';

  @override
  String get awayTitle => 'Siz yokken';

  @override
  String awayMore(int count) {
    return 've $count hareket daha';
  }

  @override
  String get ok => 'Tamam';

  @override
  String get calmSpeaking => 'Bulut konuşuyor';

  @override
  String get calmListening => 'Seni dinliyorum';

  @override
  String calmHeard(String words) {
    return 'Sen: $words';
  }

  @override
  String get calmTouchPicture => 'Bir resme dokunabilirsin';

  @override
  String get calmTapToTalk => 'Konuşmak için dokun';

  @override
  String get calmReplay => 'Tekrar dinle';

  @override
  String get calmHintQuiet => 'Susması için dokun';

  @override
  String get calmHintWake => 'Konuşması için dokun';

  @override
  String get calmBreatheIn => 'Burnundan nefes al';

  @override
  String get calmBreatheOut => 'Ağzından yavaşça ver';

  @override
  String get calmBreatheStill => 'Yavaşça nefes al ve ver';

  @override
  String get childAdd => 'Çocuk ekle';

  @override
  String get childEdit => 'Çocuk profili';

  @override
  String get childEditAction => 'Profili düzenle';

  @override
  String get childrenTitle => 'Çocuklar';

  @override
  String get childName => 'Adı';

  @override
  String childAge(int age) {
    return 'Yaşı: $age';
  }

  @override
  String childYears(int age) {
    return '$age yaş';
  }

  @override
  String get childPicture => 'Profil resmi';

  @override
  String get childSaveAndPair => 'Kaydet ve eşleştirme kodu al';

  @override
  String get childSaved => 'Profil kaydedildi';

  @override
  String get interests => 'İlgi alanları';

  @override
  String get interestsHint =>
      '\"Aynısını Bul\" oyununda bu resimler daha sık çıkar.';

  @override
  String get interestsPick => 'İlgi alanı seç';

  @override
  String get interestsSearch => 'Ara veya kendin yaz';

  @override
  String interestsAddOwn(String name) {
    return '\"$name\" ekle';
  }

  @override
  String get interestsNotFound => 'Listede yok. Kendiniz ekleyebilirsiniz.';

  @override
  String interestsFull(int count) {
    return 'En fazla $count ilgi alanı seçilebilir.';
  }

  @override
  String interestsDone(int count) {
    return 'Tamam ($count)';
  }

  @override
  String get clearSearch => 'Aramayı temizle';

  @override
  String get leaveTitle => 'Kaydetmeden çıkılsın mı?';

  @override
  String get leaveMessage => 'Yaptığınız değişiklikler kaybolacak.';

  @override
  String get leaveConfirm => 'Kaydetmeden çık';

  @override
  String get leaveStay => 'Düzenlemeye dön';

  @override
  String get mobilePhone => 'Cep telefonu';

  @override
  String get copyAddress => 'Adresi kopyala';
}
