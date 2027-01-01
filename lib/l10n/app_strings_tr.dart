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
  String alertTapHint(String time) {
    return '$time · Dokunun';
  }

  @override
  String percent(int value) {
    return '%$value';
  }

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
      'Yol tarifi için konumunuz gerekiyor. iPhone Ayarları\'nda Autism Support → Konum bölümünden \"Uygulamayı Kullanırken\"i seçin.';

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

  @override
  String get sectionCompanion => 'Konuşalım';

  @override
  String get sectionGames => 'Oyunlar';

  @override
  String get sectionVideos => 'Videolar';

  @override
  String get sectionSchedule => 'Günüm';

  @override
  String get sectionCards => 'Kartlar';

  @override
  String get sectionCalm => 'Sakinleş';

  @override
  String get moodHappy => 'Mutlu';

  @override
  String get moodCalm => 'Sakin';

  @override
  String get moodSad => 'Üzgün';

  @override
  String get moodAngry => 'Kızgın';

  @override
  String get moodScared => 'Korkmuş';

  @override
  String get moodTired => 'Yorgun';

  @override
  String get actionGames => 'Oyun oynayalım';

  @override
  String get actionVideos => 'Video izleyelim';

  @override
  String get actionTalkToFamily => 'Ailemle konuşayım';

  @override
  String get actionHelp => 'Yardım iste';

  @override
  String get gameMatch => 'Aynısını Bul';

  @override
  String get gameMatchHint => 'Aynı resmi bul';

  @override
  String get gameMatchSkill => 'Görsel dikkat';

  @override
  String get gameMatchAsk => 'Aynısını bul';

  @override
  String get gameColors => 'Renkler';

  @override
  String get gameColorsHint => 'Rengi eşleştir';

  @override
  String get gameColorsSkill => 'Renk tanıma';

  @override
  String gameColorsAsk(Object color) {
    return '$color olanı bul';
  }

  @override
  String get gameEmotions => 'Duygular';

  @override
  String get gameEmotionsHint => 'Duyguyu bul';

  @override
  String get gameEmotionsSkill => 'Duygu tanıma';

  @override
  String gameEmotionsAsk(Object mood) {
    return '$mood olan yüzü bul';
  }

  @override
  String get gameCounting => 'Sayalım';

  @override
  String get gameCountingHint => 'Kaç tane olduğunu say';

  @override
  String get gameCountingSkill => 'Sayma';

  @override
  String get gameSequence => 'Sırala';

  @override
  String get gameSequenceHint => 'Adımları sırayla diz';

  @override
  String get gameSequenceSkill => 'Sıralama ve rutin';

  @override
  String gameSequenceStep(Object title, Object step) {
    return '$title: $step. adım';
  }

  @override
  String get gameMemory => 'Hafıza';

  @override
  String get gameMemoryHint => 'Eş kartları bul';

  @override
  String get gameMemorySkill => 'Görsel hafıza';

  @override
  String get colorRed => 'Kırmızı';

  @override
  String get colorBlue => 'Mavi';

  @override
  String get colorGreen => 'Yeşil';

  @override
  String get colorYellow => 'Sarı';

  @override
  String get colorOrange => 'Turuncu';

  @override
  String get colorPurple => 'Mor';

  @override
  String get countApples => 'Kaç tane elma var?';

  @override
  String get countStars => 'Kaç tane yıldız var?';

  @override
  String get countFish => 'Kaç tane balık var?';

  @override
  String get countBalloons => 'Kaç tane balon var?';

  @override
  String get countFlowers => 'Kaç tane çiçek var?';

  @override
  String get countCars => 'Kaç tane araba var?';

  @override
  String get routineHands => 'Ellerimizi yıkayalım';

  @override
  String get stepWet => 'Islat';

  @override
  String get stepSoap => 'Sabunla';

  @override
  String get stepRub => 'Ov';

  @override
  String get stepRinse => 'Durula';

  @override
  String get stepDry => 'Kurula';

  @override
  String get routineTeeth => 'Dişlerimizi fırçalayalım';

  @override
  String get stepTakeBrush => 'Fırçayı al';

  @override
  String get stepPaste => 'Macun sür';

  @override
  String get stepBrush => 'Fırçala';

  @override
  String get stepRinseMouth => 'Çalkala';

  @override
  String get routineDress => 'Giyinelim';

  @override
  String get stepShirt => 'Tişört';

  @override
  String get stepTrousers => 'Pantolon';

  @override
  String get stepSocks => 'Çorap';

  @override
  String get stepShoes => 'Ayakkabı';

  @override
  String get routineSleep => 'Uyku zamanı';

  @override
  String get stepBath => 'Banyo';

  @override
  String get stepPyjamas => 'Pijama';

  @override
  String get stepStory => 'Masal';

  @override
  String get stepSleep => 'Uyku';

  @override
  String get cardMe => 'Ben';

  @override
  String get cardWant => 'İstiyorum';

  @override
  String get cardDontWant => 'İstemiyorum';

  @override
  String get cardWater => 'Su';

  @override
  String get cardFood => 'Yemek';

  @override
  String get cardToilet => 'Tuvalet';

  @override
  String get cardPlay => 'Oyun';

  @override
  String get cardBreak => 'Mola';

  @override
  String get cardYes => 'Evet';

  @override
  String get cardNo => 'Hayır';

  @override
  String get cardMum => 'Anne';

  @override
  String get cardDad => 'Baba';

  @override
  String get cardHurts => 'Acıyor';

  @override
  String get cardGoHome => 'Eve gitmek';

  @override
  String get videoHands => 'Ellerimizi Yıkayalım';

  @override
  String get videoTeeth => 'Dişlerimizi Fırçalayalım';

  @override
  String get videoFeelings => 'Duygularımızı Tanıyalım';

  @override
  String get videoBreathing => 'Birlikte Nefes Alalım';

  @override
  String get videoHello => 'Merhaba Demek';

  @override
  String get skillSelfCare => 'Öz bakım';

  @override
  String get skillCalming => 'Sakinleşme';

  @override
  String get skillSocial => 'Sosyal beceri';

  @override
  String get timeJustNow => 'az önce';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes dk önce';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours sa önce';
  }

  @override
  String timeDaysAgo(int days) {
    return '$days gün önce';
  }

  @override
  String timeHours(Object hours) {
    return '$hours sa';
  }

  @override
  String timeHoursMinutes(Object hours, Object minutes) {
    return '$hours sa $minutes dk';
  }

  @override
  String timeSeconds(Object seconds) {
    return '$seconds sn';
  }

  @override
  String timeMinutesSeconds(Object minutes, Object seconds) {
    return '$minutes dk $seconds sn';
  }

  @override
  String get yesterday => 'Dün';

  @override
  String get monthNames => 'Oca Şub Mar Nis May Haz Tem Ağu Eyl Eki Kas Ara';

  @override
  String get weekdayNames => 'Pzt Sal Çar Per Cum Cmt Paz';

  @override
  String dayAndMonth(Object day, Object month) {
    return '$day $month';
  }

  @override
  String locationUpdated(Object ago, Object time) {
    return 'Güncellendi: $ago ($time)';
  }

  @override
  String get helpNoLocation => 'Konum henüz gelmedi.';

  @override
  String helpLocationAt(Object ago) {
    return 'Konum: $ago';
  }

  @override
  String get helpTellChild =>
      'Çocuğunuza gördüğünüzü bildirin; ekranında \"Ailen geliyor\" yazacak.';

  @override
  String get holdToTalk => 'Basılı tut ve konuş';

  @override
  String get youAreTalking => 'Konuşuyorsun… bırakınca biter';

  @override
  String get walkieOpeningNow => 'Telsiz açılıyor…';

  @override
  String get connectionNone => 'Bağlantı kurulamadı';

  @override
  String get walkieNoMic =>
      'Mikrofon izni yok · yalnızca dinleyebilirsin (Ayarlar → Autism Support → Mikrofon)';

  @override
  String get pinSet => 'PIN\'inizi belirleyin';

  @override
  String get parentAreaReason =>
      'Ebeveyn alanına geçmek için kimliğinizi doğrulayın';

  @override
  String get language => 'Dil';

  @override
  String get languageHint =>
      'Uygulama, Bulut ve videolar bu dilde konuşur. Bu telefon için geçerlidir.';

  @override
  String get sayImSad => 'Üzgünüm';

  @override
  String get sayImHappy => 'Mutluyum';

  @override
  String get sayImScared => 'Korkuyorum';

  @override
  String get sayImAngry => 'Kızgınım';

  @override
  String get sayImTired => 'Yoruldum';

  @override
  String get sayTooLoud => 'Ses çok fazla';

  @override
  String get sayWantToPlay => 'Oynamak istiyorum';

  @override
  String get sayWantHug => 'Sarılmak istiyorum';

  @override
  String get breathStart => 'Birlikte nefes alalım. Rahatça otur.';

  @override
  String get breathIn1 => 'Burnundan yavaşça nefes al.';

  @override
  String get breathOut1 => 'Şimdi ağzından yavaşça ver.';

  @override
  String get breathIn2 => 'Yine burnundan yavaşça al.';

  @override
  String get breathOut2 => 'Ve yavaşça ver.';

  @override
  String get breathIn3 => 'Bir kez daha, yavaşça al.';

  @override
  String get breathOut3 => 'Ve bırak.';

  @override
  String get breathEnd => 'Çok güzel yaptın. Şimdi biraz daha sakinsin.';

  @override
  String get breakTimeUp =>
      'Bugünlük ekran süresi bitti.\nYarın yine görüşürüz!';

  @override
  String get breakRest => 'Şimdi dinlenme zamanı.';

  @override
  String get breakTitle => 'Mola zamanı';

  @override
  String get familyComingSpoken =>
      'Ailen geliyor! Haberini gördüler ve yanına geliyorlar.';

  @override
  String get bannerComingTalk => 'Ailen geliyor · Konuşmak için dokun';

  @override
  String get bannerWalkieTalk => 'Ailen telsizde · Konuşmak için dokun';

  @override
  String get familyComing => 'Ailen geliyor';

  @override
  String get hello => 'Merhaba';

  @override
  String childStars(int stars) {
    return '⭐ $stars yıldızın var';
  }

  @override
  String get moodQuestion => 'Bugün nasıl hissediyorsun?';

  @override
  String get moodShared => 'Ailen nasıl hissettiğini görebilir.';

  @override
  String get walkieChildWaiting => 'Ailen gelince konuşabilirsin';

  @override
  String get walkieChildPeer => 'Ailen konuşuyor, dinle';

  @override
  String get walkieChildHeard => 'Seni duyuyorlar';

  @override
  String get walkieOpening => 'Telsiz açılıyor';

  @override
  String get connecting => 'Bağlanıyor';

  @override
  String get walkieChildUnavailable => 'Şu an konuşulamıyor';

  @override
  String get walkieChildNoMic => 'Mikrofon kapalı. Ailenden yardım iste.';

  @override
  String get walkieFamilyHears => 'Ailen seni duyuyor';

  @override
  String get walkieReleaseHint => 'Bitince düğmeyi bırak.';

  @override
  String get walkieFamilyTalks => 'Ailen konuşuyor';

  @override
  String get walkieListenHint => 'Sessizce dinle.';

  @override
  String get walkieFamilyHere => 'Ailen burada!';

  @override
  String get walkieHoldHint => 'Düğmeye basılı tut, konuş, sonra bırak.';

  @override
  String get walkieFamilySoon => 'Ailen birazdan gelir';

  @override
  String get walkieFamilySoonHint =>
      'Ailen telsizi açınca burada konuşabilirsiniz.';

  @override
  String get walkieNotWorking => 'Telsiz şu an çalışmıyor';

  @override
  String get askFamily => 'Ailenden yardım isteyebilirsin.';

  @override
  String get waitABit => 'Biraz bekle.';

  @override
  String get sectionClosedTitle => 'Bu bölüm şu an kapalı';

  @override
  String get sectionClosedHint => 'Ana sayfada başka bir şey seçebilirsin.';

  @override
  String get homePage => 'Ana sayfa';

  @override
  String get cardsTouch => 'Kartlara dokun';

  @override
  String get cardsSay => 'Söyle';

  @override
  String get cardsClear => 'Temizle';

  @override
  String get companionAskAgain =>
      'Şimdi nasıl hissediyorsun? Bana söyleyebilir ya da bir resim seçebilirsin.';

  @override
  String get companionListening => 'Seni dinliyorum…';

  @override
  String get companionPictures => 'Resimlerden birini seçerek konuşabilirsin.';

  @override
  String get companionStopListening => 'Dinlemeyi bitir';

  @override
  String get companionTapToStop => 'Bitirmek için dokun';

  @override
  String get gameTryAgain => 'Tekrar deneyelim';

  @override
  String get gameGreat => 'Harika!';

  @override
  String get gameGreatStar => 'Harika! 🌟';

  @override
  String gameRound(Object total, Object current) {
    return '$total turdan $current.';
  }

  @override
  String get gameDoneTitle => 'Harika oynadın!';

  @override
  String gameStarsWon(int stars) {
    return '⭐ × $stars yıldız kazandın';
  }

  @override
  String get gameTriedWell => 'Çok güzel denedin.';

  @override
  String get gamePlayAgain => 'Tekrar oyna';

  @override
  String get gameOther => 'Başka oyun';

  @override
  String get memorySpoken => 'Kartlara dokun ve eşlerini bul.';

  @override
  String get memoryFoundStar => 'Eşini buldun! 🌟';

  @override
  String get memoryAll => 'Harika! Hepsini buldun.';

  @override
  String get memoryFound => 'Eşini buldun!';

  @override
  String get memoryTitle => 'Eş kartları bul';

  @override
  String get memoryHidden => 'Kapalı kart';

  @override
  String sequenceSpoken(Object title) {
    return '$title. Önce ne yapıyoruz?';
  }

  @override
  String sequenceDone(Object step) {
    return '$step. Harika! Doğru sırayla yaptın.';
  }

  @override
  String get helpSending => 'Ailene haber veriyorum…';

  @override
  String get helpUnsent => 'Ailene henüz ulaşamadım.';

  @override
  String get helpUnsentAdult =>
      'Yanında bir büyük varsa ondan yardım iste. Haberin hazır, birazdan kendiliğinden gidecek.';

  @override
  String get helpUnsentCall =>
      'Aileni arayabilirsin. Haberin hazır, birazdan kendiliğinden gidecek.';

  @override
  String get helpSent => 'Ailene haber verdim.';

  @override
  String get helpSentHint =>
      'Sakin ol, güvendesin. Birazdan seninle olacaklar. Beklerken yavaşça nefes alabilirsin.';

  @override
  String get helpUnseen => 'Ailen haberi henüz görmedi.';

  @override
  String get helpUnseenAdult =>
      'Haberin onları bekliyor. Yanında bir büyük varsa ondan yardım iste.';

  @override
  String get helpUnseenCall => 'Haberin onları bekliyor. İstersen aileni ara.';

  @override
  String get helpComing => 'Ailen geliyor! 💛';

  @override
  String get helpComingHint => 'Haberini gördüler ve yanına geliyorlar.';

  @override
  String get back => 'Geri';

  @override
  String helpCannotCall(Object phone) {
    return 'Bu cihaz arama yapamıyor. Numarayı bir büyüğe göster:\n$phone';
  }

  @override
  String get talkToFamily => 'Ailemle konuş';

  @override
  String get homeScreen => 'Ana ekran';

  @override
  String get callFamily => 'Aileni ara';

  @override
  String get breatheTogether => 'Birlikte nefes alalım';

  @override
  String get helpByMistake => 'Yanlışlıkla bastım';

  @override
  String get locationDenied => 'Konum izni kapalı';

  @override
  String get locationSetupDenied =>
      'Çocuğunuzun yerini görebilmeniz için iPhone Ayarları\'nda Autism Support → Konum bölümünden \"Uygulamayı Kullanırken\"i seçin ve \"Kesin Konum\"u açın.';

  @override
  String get locationServicesOff => 'Konum Servisleri kapalı';

  @override
  String get locationSetupServices =>
      'Bu telefonda konum tamamen kapalı. Ayarlar → Gizlilik ve Güvenlik → Konum Servisleri\'ni açın.';

  @override
  String get forParent => 'Ebeveyn için';

  @override
  String get locationSetupAsk =>
      'Çocuğunuzun yerini yalnızca siz görürsünüz. iPhone sorduğunda \"Uygulamayı Kullanırken İzin Ver\"i seçin; \"Kesin Konum\" açık kalsın.';

  @override
  String get locationAllow => 'İzinleri ver';

  @override
  String get locationSharing => 'Konum paylaşımı';

  @override
  String get notNow => 'Şimdi değil';

  @override
  String get exitPinHint =>
      'Çocuk modundan çıkarken bu PIN sorulur. Çocuğunuza söylemeyin.';

  @override
  String get exitPinTitle => 'Çıkış PIN\'i belirleyin';

  @override
  String get videoMissing => 'Video bulunamadı';

  @override
  String get videoAgain => 'Tekrar izle';

  @override
  String get videoPause => 'Durdur';

  @override
  String get videoPlay => 'Oynat';

  @override
  String get videoRestart => 'Baştan başlat';

  @override
  String scheduleStepSpoken(Object step) {
    return 'Aferin! $step bitti.';
  }

  @override
  String get scheduleAllDone => 'Bugünkü adımların bitti.';

  @override
  String get scheduleNow => 'Şimdi';

  @override
  String get scheduleDone => 'Bitti';

  @override
  String get scheduleNext => 'Sonra';

  @override
  String get hintCompanion => 'Bulut ile sohbet et';

  @override
  String get hintGames => 'Eğitici oyunlar';

  @override
  String get hintVideos => 'İzle ve öğren';

  @override
  String get hintSchedule => 'Bugünkü adımlar';

  @override
  String get hintCards => 'Ne istediğini göster';

  @override
  String get hintWalkie => 'Ailenle konuş';

  @override
  String get hintCalm => 'Yavaşça nefes al';

  @override
  String get help => 'Yardım';

  @override
  String get switchToParent => 'Ebeveyn moduna geç';

  @override
  String get pairingWrongCode =>
      'Kod yanlış veya süresi dolmuş. Ebeveyn telefonundan yeni kod alın.';

  @override
  String get connectionFailed =>
      'Bağlantı kurulamadı. İnterneti kontrol edip tekrar deneyin.';

  @override
  String get pairingRejected =>
      'Bağlantı onaylanmadı. Yeni kodla tekrar deneyebilirsiniz.';

  @override
  String get pairingTitle => 'Cihazı Eşleştir';

  @override
  String pairingIntro(Object length) {
    return 'Ebeveyn telefonunun ana sayfasında \"Cihaz eşleştir\"e dokunun ve çıkan $length haneli kodu buraya girin.';
  }

  @override
  String get pairingButton => 'Eşleştir';

  @override
  String pairingDemoCode(Object code) {
    return 'Demo kodu: $code';
  }

  @override
  String get pairingWaiting => 'Onay bekleniyor';

  @override
  String get pairingCompare =>
      'Ebeveyn telefonunda da bu sayı çıkacak. Aynıysa oradan onaylayın.';

  @override
  String get nameMissing => 'Lütfen adınızı yazın.';

  @override
  String get registerTitle => 'Kayıt Ol';

  @override
  String get fullName => 'Ad Soyad';

  @override
  String get email => 'E-posta';

  @override
  String get registerConsent =>
      'Aydınlatma metnini okudum; çocuğumun verilerinin ve konumunun işlenmesine onay veriyorum.';

  @override
  String get createAccount => 'Hesap oluştur';

  @override
  String get confirmAccount => 'Ebeveyn hesabınızı doğrulayın';

  @override
  String get accountPassword => 'Hesap şifresi';

  @override
  String get confirm => 'Onayla';

  @override
  String get bulut => 'Bulut';

  @override
  String codeInputLabel(Object length) {
    return 'Doğrulama kodu, $length hane';
  }

  @override
  String get talkButtonLabel => 'Bas-konuş düğmesi';

  @override
  String get parentPin => 'Ebeveyn PIN\'i';

  @override
  String pinWait(Object time) {
    return 'Çok fazla yanlış deneme. Yeniden deneme saati: $time';
  }

  @override
  String get pinWrong => 'PIN yanlış, tekrar deneyin.';

  @override
  String get pinForgot => 'PIN\'imi unuttum';

  @override
  String get pinsDiffer => 'İki PIN aynı değil, baştan girin.';

  @override
  String get pinRepeat => 'PIN\'inizi bir kez daha girin';

  @override
  String get micNeeded => 'Mikrofon izni gerekiyor (Ayarlar → Autism Support).';

  @override
  String get holdToTalkHint => 'Konuşmak için düğmeyi basılı tut.';

  @override
  String recording(Object time) {
    return 'Dinliyorum… $time';
  }

  @override
  String get sending => 'Gönderiliyor…';

  @override
  String get quickActions => 'Hızlı işlemler';

  @override
  String get today => 'Bugün';

  @override
  String get goodMorning => 'Günaydın';

  @override
  String get goodAfternoon => 'İyi günler';

  @override
  String get goodEvening => 'İyi akşamlar';

  @override
  String get firstChildTitle => 'İlk çocuk profilini ekleyin';

  @override
  String get firstChildHint =>
      'Profil oluşturunca çocuğunuzun cihazını eşleştirebilir ya da bu telefonu çocuk moduna alabilirsiniz.';

  @override
  String get add => 'Ekle';

  @override
  String childSummary(Object age, int stars) {
    return '$age yaş · ⭐ $stars yıldız';
  }

  @override
  String get rightNow => 'ŞU AN';

  @override
  String get switchToChild => 'Çocuk moduna geç';

  @override
  String get switchToChildHint =>
      'Telefonu çocuğunuza verin. Geri dönmek için Face ID veya PIN gerekir.';

  @override
  String get location => 'Konum';

  @override
  String get locationTileHint => 'Son görülen yer';

  @override
  String get walkie => 'Telsiz';

  @override
  String get walkieTileHint => 'Canlı konuş';

  @override
  String get dailySchedule => 'Günlük program';

  @override
  String get scheduleTileHint => 'Resimli adımlar';

  @override
  String get restrictions => 'Kısıtlamalar';

  @override
  String get restrictionsTileHint => 'Süre ve içerik';

  @override
  String get reports => 'Raporlar';

  @override
  String get lastSevenDays => 'Son 7 gün';

  @override
  String get pairDevice => 'Cihaz eşleştir';

  @override
  String get connectPhone => 'Telefon bağla';

  @override
  String phonesConnected(int phones) {
    return '$phones telefon bağlı';
  }

  @override
  String get noMoodYet => 'Henüz duygu seçilmedi';

  @override
  String lastMood(Object mood) {
    return 'Son duygu: $mood';
  }

  @override
  String get noMoodHint =>
      'Çocuğunuz \"Konuşalım\"da modunu seçince burada görünür.';

  @override
  String correctOf(Object correct, Object total) {
    return '$correct/$total doğru';
  }

  @override
  String get seeFullReport => 'Tüm raporu gör';

  @override
  String get locationUpdates =>
      'Çocuk modu açıkken konum birkaç dakikada bir güncellenir.';

  @override
  String get addChildFirst => 'Önce bir çocuk ekleyin.';

  @override
  String get sharingUnknown => 'Bilinmiyor';

  @override
  String get sharingUnknownHint =>
      'Çocuğun cihazında uygulama açılınca izin durumu burada görünür.';

  @override
  String get sharingThisPhone => 'Bu telefon';

  @override
  String get sharingThisPhoneHint =>
      'Çocuk modu sizin telefonunuzda açılıyor; gösterilen yer bu telefonun konumu.';

  @override
  String get sharingApproximate => 'Yaklaşık konum';

  @override
  String get sharingApproximateHint =>
      'Konum kilometreler düzeyinde. Çocuğun cihazında Ayarlar → Autism Support → Konum → \"Kesin Konum\"u açın.';

  @override
  String get sharingPrecise => 'Açık · Kesin';

  @override
  String get sharingPreciseHint =>
      'Çocuk modu açıkken, ekran kilitlense de gelir. Çocuk uygulamayı kaydırıp tamamen kapatırsa durur.';

  @override
  String get sharingNotAsked => 'İzin henüz verilmedi';

  @override
  String get sharingNotAskedHint =>
      'Çocuğun cihazında uygulamayı açın ve \"Konum paylaşımı\" ekranında \"İzinleri ver\"e dokunun.';

  @override
  String get sharingDeniedHint =>
      'Çocuğun cihazında Ayarlar → Autism Support → Konum → \"Uygulamayı Kullanırken\"i seçin.';

  @override
  String get sharingServicesHint =>
      'Çocuğun cihazında Ayarlar → Gizlilik ve Güvenlik → Konum Servisleri\'ni açın.';

  @override
  String get unlockReason =>
      'Ebeveyn alanını açmak için kimliğinizi doğrulayın';

  @override
  String get unlockFaceId => 'Face ID ile aç';

  @override
  String get unlockPin => 'PIN ile gir';

  @override
  String get unlockTryFaceId => 'Face ID ile dene';

  @override
  String get parentArea => 'Ebeveyn alanı';

  @override
  String get unlockHint => 'Devam etmek için kimliğinizi doğrulayın';

  @override
  String unlockHintFor(Object email) {
    return '$email · Devam etmek için kimliğinizi doğrulayın';
  }

  @override
  String get tabHome => 'Ana Sayfa';

  @override
  String get settings => 'Ayarlar';

  @override
  String walkieParentWaiting(Object name) {
    return '$name telsizi açınca konuşabilirsiniz';
  }

  @override
  String walkiePeerTalkingNow(Object name) {
    return '$name konuşuyor…';
  }

  @override
  String get walkieParentTalking => 'Konuşuyorsunuz… bırakınca biter';

  @override
  String get walkieParentNoMic =>
      'Mikrofon izni yok · yalnızca dinleyebilirsiniz (Ayarlar → Autism Support → Mikrofon)';

  @override
  String get walkieDemo =>
      'Demo modu: canlı ses için iki telefon ve Firebase bağlantısı gerekir.';

  @override
  String get walkieHearsYou => 'Sizi duyuyor';

  @override
  String walkieHearsYouHint(Object name) {
    return 'Sesiniz $name\'in telefonundan anında çıkıyor.';
  }

  @override
  String walkiePeerTalks(Object name) {
    return '$name konuşuyor';
  }

  @override
  String get walkiePeerTalksHint => 'Dinleyin; bitince siz konuşabilirsiniz.';

  @override
  String get connectingNow => 'Bağlanıyor…';

  @override
  String get walkieConnectingHint => 'Ses bağlantısı kuruluyor.';

  @override
  String walkieNotYet(Object name) {
    return '$name henüz telsizde değil';
  }

  @override
  String walkieNotYetHint(Object name) {
    return '$name\'in ekranında \"Ailen telsizde\" yazısı çıktı. Telsizi açınca ikiniz de anında konuşabilirsiniz.';
  }

  @override
  String get walkieChannelOpen => 'Kanal açık';

  @override
  String walkieChannelHint(Object name) {
    return 'Düğmeye basılı tutup konuşun; $name sizi anında duyar. Bırakınca $name cevap verebilir.';
  }

  @override
  String get walkieFailed => 'Ses bağlantısı kurulamadı';

  @override
  String get walkieFailedHint =>
      'İki telefonun da internete bağlı olduğunu kontrol edin. Telsiz denemeyi sürdürüyor.';

  @override
  String get statusConnected => 'Bağlı';

  @override
  String get statusWaiting => 'Bekleniyor';

  @override
  String get statusFailed => 'Bağlanamadı';

  @override
  String reportsOf(Object name) {
    return '$name · Raporlar';
  }

  @override
  String get reportsEmpty => 'Son 7 günde kayıt yok';

  @override
  String get reportsEmptyHint =>
      'Çocuğunuz uygulamayı kullandıkça süreler, oyun sonuçları ve duygular burada görünür.';

  @override
  String get reportTotal => 'Toplam';

  @override
  String get reportDailyAverage => 'Günlük ort.';

  @override
  String get reportGameCorrect => 'Oyunda doğru';

  @override
  String get reportDailyUse => 'Günlük kullanım';

  @override
  String get reportBySection => 'Bölümlere göre';

  @override
  String get reportNoSections => 'Bu hafta bölüm kullanımı yok.';

  @override
  String get reportMoods => 'Duygu günlüğü';

  @override
  String get reportNoMoods =>
      'Bu hafta duygu seçilmedi. Çocuğunuz ana ekranda \"Bugün nasıl hissediyorsun?\" sorusuna cevap verince burada görünür.';

  @override
  String reportSessions(int sessions, Object time) {
    return '$sessions oturum · $time';
  }

  @override
  String reportRate(Object percent) {
    return '%$percent doğru';
  }

  @override
  String get screenTime => 'Ekran süresi';

  @override
  String get dailyLimit => 'Günlük süre sınırı';

  @override
  String get dailyLimitHint => 'Oyunlar, Videolar ve Konuşalım sayılır';

  @override
  String dailyLimitValue(Object minutes) {
    return 'Günde $minutes dakika';
  }

  @override
  String minutesShort(Object minutes) {
    return '$minutes dk';
  }

  @override
  String allowedHours(Object from, Object to) {
    return 'Kullanım saatleri: $from:00 – $to:00';
  }

  @override
  String get difficulty => 'Oyun zorluğu';

  @override
  String get difficultyEasy => 'Kolay';

  @override
  String get difficultyMedium => 'Orta';

  @override
  String get difficultyHard => 'Zor';

  @override
  String get sensorySettings => 'Duyusal ayarlar';

  @override
  String get sounds => 'Sesler';

  @override
  String get soundsHint =>
      'Bulut, yönergeler ve videolar. Kapalıyken de Kartlar konuşur: çocuğunuzun kendi sözüdür.';

  @override
  String get animations => 'Animasyonlar';

  @override
  String get animationsHint => 'Kapalıyken ekranlar tamamen durağan olur';

  @override
  String get scheduleReset => 'Yeni gün: tüm adımları sıfırla';

  @override
  String get scheduleAddStep => 'Adım ekle';

  @override
  String get scheduleEmpty => 'Programda adım yok.';

  @override
  String get stepCompleted => 'Tamamlandı';

  @override
  String get stepWaiting => 'Bekliyor';

  @override
  String get stepName => 'Adım (ör. Elini yıka)';

  @override
  String get faceIdEnableReason => 'Face ID ile kilidi açmayı etkinleştirin';

  @override
  String get faceIdFailed =>
      'Face ID doğrulanamadı. Cihaz ayarlarından Face ID\'yi kontrol edin.';

  @override
  String get updateMyDetails => 'Bilgilerimi güncelle';

  @override
  String get updateMyDetailsHint => 'Ad, e-posta, telefon ve şifre';

  @override
  String get security => 'Güvenlik';

  @override
  String get faceIdLock => 'Face ID ile kilit';

  @override
  String get faceIdLockHint => 'Ebeveyn alanına geçerken Face ID sorulur';

  @override
  String get changePin => 'Ebeveyn PIN\'ini değiştir';

  @override
  String get changePinHint => 'Face ID kullanılamadığında sorulur';

  @override
  String get thisDevice => 'Bu cihaz';

  @override
  String switchToChildFor(Object name) {
    return '$name için çocuk moduna geç';
  }

  @override
  String get faceIdToReturn => 'Geri dönmek için Face ID gerekir';

  @override
  String get makeChildsPhone => 'Bu telefonu çocuğumun telefonu yap';

  @override
  String get makeChildsPhoneHint => 'Başka bir telefondan kodla eşleştirilir';

  @override
  String get makeChildsPhoneAsk => 'Bu telefon çocuğunuzun telefonu olsun mu?';

  @override
  String get makeChildsPhoneDetail =>
      'Ebeveyn alanından çıkılacak ve eşleştirme kodu istenecek. Kodu, ebeveyn hesabınızın açık olduğu başka bir telefondan alabilirsiniz.';

  @override
  String get change => 'Değiştir';

  @override
  String get privacy => 'Gizlilik';

  @override
  String get privacyDetail =>
      'Bulut ile yapılan sohbetler kaydedilmez; yalnızca seçilen duygu raporlarda görünür. Konum ve sesli mesajlar yalnızca sizin ve eşleşmiş cihazın erişebildiği şekilde saklanır.';

  @override
  String get signOutAsk => 'Çıkış yapmak istediğinize emin misiniz?';

  @override
  String get signOutDetail =>
      'Tekrar girmek için e-posta ve şifreniz, ardından Face ID gerekecek.';

  @override
  String get newPin => 'Yeni PIN';

  @override
  String get currentPin => 'Şimdiki PIN\'iniz';

  @override
  String get emailLinkSent =>
      'Yeni adrese onay bağlantısı gönderdik; onaylayınca e-postanız değişir.';

  @override
  String get emailUpdated => 'E-postanız güncellendi.';

  @override
  String get changeEmail => 'E-postayı değiştir';

  @override
  String get newEmail => 'Yeni e-posta';

  @override
  String get currentPassword => 'Mevcut şifre';

  @override
  String get phoneAdded => 'Telefon numaranız doğrulandı ve eklendi.';

  @override
  String get phoneNumber => 'Telefon numarası';

  @override
  String get enterSmsCode => 'SMS kodunu girin';

  @override
  String smsCodeSentTo(Object phone) {
    return '$phone numarasına gönderilen 6 haneli kodu girin.';
  }

  @override
  String get verify => 'Doğrula';

  @override
  String get newPasswordsDiffer => 'Yeni şifreler aynı değil.';

  @override
  String get passwordChangedShort => 'Şifreniz değiştirildi.';

  @override
  String get nameUpdated => 'Adınız güncellendi.';

  @override
  String get signInDetails => 'Giriş bilgileri';

  @override
  String get phone => 'Telefon';

  @override
  String get phoneNotAdded => 'Eklenmedi · şifremi unuttum için ekleyin';

  @override
  String phoneVerified(Object phone) {
    return '$phone · doğrulandı';
  }

  @override
  String get profileSecurityNote =>
      'E-posta ve şifre değişikliklerinde güvenliğiniz için mevcut şifreniz sorulur. Telefon numarası SMS koduyla doğrulanmadan eklenmez.';

  @override
  String get notPaired => 'Bağlanmadı';

  @override
  String get activeNow => 'Şu an aktif';

  @override
  String get noActivity => 'Bir etkinlikte değil';

  @override
  String get newPhoneTitle => 'Yeni telefon bağlanmak istiyor';

  @override
  String newPhoneAsk(Object name) {
    return 'Bir telefon $name profilinin kodunu girdi. O telefonun ekranında bu sayı yazıyor mu?';
  }

  @override
  String get newPhoneWarning => 'Kodu siz girmediyseniz reddedin.';

  @override
  String get newPhoneReject => 'Farklı, reddet';

  @override
  String get newPhoneApprove => 'Aynı, onayla';

  @override
  String asksForHelp(Object name) {
    return '$name yardım istiyor';
  }

  @override
  String get helpOnMyWay => 'Gördüm, geliyorum';

  @override
  String get talkByWalkie => 'Telsizle konuş';

  @override
  String onYourWay(Object name) {
    return '$name için yola çıktınız';
  }

  @override
  String get closeCallHint => 'Yanına ulaşınca çağrıyı kapatın';

  @override
  String get close => 'Kapat';

  @override
  String get helpPhoneAdd => 'Yardım numarası ekleyin';

  @override
  String get helpPhoneAddHint =>
      'İnternet yokken Yardım\'a basılırsa çocuğunuz sizi arayabilsin.';

  @override
  String helpPhoneOf(Object name) {
    return 'Yardım numarası · $name';
  }

  @override
  String get helpPhoneMissing => 'Ekli değil. İnternet yokken sizi arayamaz.';

  @override
  String get helpPhone => 'Yardım numarası';

  @override
  String helpPhoneDetail(Object name) {
    return '$name internet yokken Yardım\'a basarsa ekranında \"Aileni ara\" düğmesi çıkar ve bu numara aranır.';
  }

  @override
  String get notifyAskTitle => 'Yardım çağrısını kaçırmayın';

  @override
  String get notifyAskDetail =>
      'Çocuğunuz Yardım\'a basınca telefonunuza bildirim gelsin. Bunun için bildirim izni gerekiyor.';

  @override
  String get allow => 'İzin ver';

  @override
  String get notifyOff => 'Bildirimler kapalı';

  @override
  String get notifyOffHint =>
      'Yardım çağrısını ancak uygulama açıkken görürsünüz. Açmak için dokunun.';

  @override
  String get codeFailed => 'Kod alınamadı. İnternet bağlantınızı kontrol edin.';

  @override
  String get removePhoneAsk => 'Telefon kaldırılsın mı?';

  @override
  String removePhoneDetail(Object name) {
    return 'Bu telefon $name profilinden çıkar ve artık yardım çağrısı gönderemez. Yeniden bağlamak için yeni kod gerekir.';
  }

  @override
  String get remove => 'Kaldır';

  @override
  String get removePhoneFailed =>
      'Telefon henüz kaldırılamadı. İnternet bağlantınızı kontrol edin.';

  @override
  String connectPhoneFor(Object name) {
    return '$name · Telefon bağla';
  }

  @override
  String get connectedPhone => 'Bağlı telefon';

  @override
  String connectedOn(Object day) {
    return '$day bağlandı';
  }

  @override
  String get phoneConnected => 'Telefon bağlandı';

  @override
  String get phoneConnectedHint => 'Kuruluma çocuğun telefonunda devam edin.';

  @override
  String get codeExpiredShort => 'Kodun süresi doldu.';

  @override
  String get newCode => 'Yeni kod al';

  @override
  String get pairingSteps =>
      'Çocuğun telefonunda uygulamayı açıp Çocuk\'u seçin ve bu kodu girin. Sonra bağlantıyı buradan onaylayın.';

  @override
  String get pairingCodeNote => 'Kod 10 dakika geçerli ve tek kullanımlıktır.';

  @override
  String helpNoticeTitle(Object name) {
    return '🆘 $name yardım istiyor';
  }

  @override
  String get helpNoticeBody =>
      'Uygulamayı açıp çocuğunuza gördüğünüzü bildirin.';

  @override
  String helpMistakeTitle(Object name) {
    return '$name yanlışlıkla bastı';
  }

  @override
  String get helpMistakeBody => 'Yardım çağrısını kendisi iptal etti.';

  @override
  String helpMistakeToast(Object title) {
    return '$title. Yardım çağrısını kendisi iptal etti.';
  }

  @override
  String newPhoneNotice(Object name) {
    return '$name için yeni telefon';
  }

  @override
  String get newPhoneNoticeBody =>
      'Bağlanmak istiyor. Onaylamak için uygulamayı açın.';

  @override
  String walkieNotice(Object name) {
    return '📻 $name telsizde';
  }

  @override
  String get walkieNoticeBody => 'Konuşmak için telsizi açın.';

  @override
  String walkieNoticeToast(Object name) {
    return '📻 $name telsizde, sizi bekliyor';
  }

  @override
  String get talk => 'Konuş';

  @override
  String get nameEmpty => 'Ad boş olamaz.';

  @override
  String get emailInvalid => 'Geçerli bir e-posta adresi girin.';

  @override
  String get phoneNoAccount =>
      'Bu telefon numarasına bağlı bir hesap yok. E-postanızla giriş yapın; numaranızı Ayarlar → Bilgilerimi güncelle\'den ekleyebilirsiniz.';

  @override
  String get currentPasswordWrong => 'Mevcut şifre hatalı.';

  @override
  String get signInFirst => 'Önce giriş yapın.';

  @override
  String get phoneInvalidExample =>
      'Geçerli bir cep telefonu girin (ör. 0555 123 45 67).';

  @override
  String get signInWrong => 'E-posta veya şifre hatalı.';

  @override
  String get emailInUse => 'Bu e-posta ile zaten bir hesap var.';

  @override
  String get passwordWeak =>
      'Şifre çok zayıf; en az 8 karakter, harf ve rakam kullanın.';

  @override
  String get signInAgainError =>
      'Güvenlik için çıkış yapıp tekrar giriş yapın.';

  @override
  String get codeWrong => 'Kod hatalı. Tekrar deneyin.';

  @override
  String get codeExpired => 'Kodun süresi doldu. Yeni kod isteyin.';

  @override
  String get linkExpired => 'Bağlantının süresi doldu. Yeni kod isteyin.';

  @override
  String get linkInvalid => 'Bağlantı/kod geçersiz veya daha önce kullanılmış.';

  @override
  String get phoneInvalid => 'Geçerli bir cep telefonu girin.';

  @override
  String get phoneInUse => 'Bu numara başka bir hesaba bağlı.';

  @override
  String get phoneSignInOff =>
      'Telefonla doğrulama henüz açık değil. E-postanızı kullanın.';

  @override
  String get smsLimit => 'SMS sınırına ulaşıldı. Biraz sonra tekrar deneyin.';

  @override
  String get noInternet => 'İnternet bağlantısı yok.';

  @override
  String get tooManyTries =>
      'Çok fazla deneme yapıldı. Biraz sonra tekrar deneyin.';

  @override
  String unknownProblem(Object code) {
    return 'Bir sorun oluştu ($code).';
  }

  @override
  String get pairingCodeFailed =>
      'Eşleştirme kodu üretilemedi, tekrar deneyin.';

  @override
  String get codeInvalid => 'Kod geçersiz. Yeni kod isteyin.';

  @override
  String codeWait(Object seconds) {
    return 'Yeni kod için $seconds saniye bekleyin.';
  }

  @override
  String get passwordShort => 'Şifre en az 8 karakter olmalı.';

  @override
  String get passwordNoLetter => 'Şifrede en az bir harf olmalı.';

  @override
  String get passwordNoDigit => 'Şifrede en az bir rakam olmalı.';

  @override
  String get pinEasy => 'Bu PIN kolay tahmin edilir, başka bir PIN seçin.';

  @override
  String get codeLocked => 'Çok fazla yanlış deneme. Yeni kod isteyin.';

  @override
  String get demoNewEmail => '📧 Yeni e-posta';

  @override
  String get demoNewSms => '💬 Yeni SMS';

  @override
  String demoCodeBody(Object code) {
    return 'Autism Support doğrulama kodunuz: $code. Bu kodu kimseyle paylaşmayın.';
  }

  @override
  String get talkOfferCalmVideo => 'Sakin bir video izleyebiliriz.';

  @override
  String talkHello(Object name) {
    return 'Merhaba $name! Ben Bulut. Bugün nasıl hissediyorsun? Bana söyleyebilir ya da aşağıdaki resimlerden birini seçebilirsin.';
  }

  @override
  String talkHelloHappy(Object name) {
    return 'Merhaba $name! Mutlu olduğunu duymak beni çok sevindirdi. Bugün seni ne mutlu etti?';
  }

  @override
  String talkHelloCalm(Object name) {
    return 'Merhaba $name. Sakin hissetmen ne güzel. Birlikte biraz sohbet edelim mi?';
  }

  @override
  String talkHelloSad(Object name) {
    return 'Merhaba $name. Üzgün hissettiğini söyledin. Bu çok normal. Ben yanındayım. İstersen birlikte yavaşça nefes alalım.';
  }

  @override
  String talkHelloAngry(Object name) {
    return 'Merhaba $name. Kızgın hissediyorsun. Kızmak da bir duygudur, sorun değil. Hadi birlikte yavaşça nefes alalım.';
  }

  @override
  String talkHelloScared(Object name, Object offer) {
    return 'Merhaba $name. Korktuğunu söyledin. Şu an güvendesin, ben buradayım. $offer';
  }

  @override
  String talkHelloTired(Object name, Object offer) {
    return 'Merhaba $name. Yorgun hissediyorsun. Biraz dinlenelim mi? $offer';
  }

  @override
  String get talkOfferBreath => 'İstersen birlikte yavaşça nefes alalım.';

  @override
  String get talkOfferFamily => 'İstersen ailenle konuşabilirsin.';

  @override
  String talkTellByWalkie(Object need) {
    return '$need Telsizle ailene söyleyebilirsin.';
  }

  @override
  String talkTellByHelp(Object need) {
    return '$need Yardım düğmesiyle ailene haber verebilirsin.';
  }

  @override
  String get talkClosed =>
      'Bu bölüm şu an kapalı. İstersen biraz sohbet edelim ya da birlikte yavaşça nefes alalım.';

  @override
  String get talkBoredNothing =>
      'Sıkıldın mı? Bana bugün ne yaptığını anlatabilirsin. Ya da birlikte yavaşça nefes alalım.';

  @override
  String get talkBored => 'Sıkıldın mı?';

  @override
  String get talkBoredGame => 'Birlikte bir oyun oynayabiliriz.';

  @override
  String get talkBoredVideo => 'Kısa bir video izleyebiliriz.';

  @override
  String get talkNegated =>
      'Bunu bana söylediğin için teşekkür ederim. Şu an nasıl hissediyorsun? Aşağıdaki resimlerden birini seçebilirsin.';

  @override
  String get talkRefused =>
      'Tamam, sorun değil. İstediğin zaman buradayım. Başka bir şey anlatmak ister misin?';

  @override
  String get talkEmpty1 => 'Seni dinliyorum. Hazır olduğunda konuşabilirsin.';

  @override
  String get talkEmpty2 =>
      'Acele etme. İstersen aşağıdaki resimlerden birini seçebilirsin.';

  @override
  String get talkNeedsHelp =>
      'Bunu bana söylediğin için teşekkür ederim. Ailene hemen haber verebiliriz. Yardım düğmesine basabilirsin.';

  @override
  String get talkTooMuch =>
      'Etraf sana çok fazla gelmiş olabilir. Bu çok normal. Sessiz bir yere geçebilir ya da kulaklarını kapatabilirsin. İstersen birlikte nefes alalım.';

  @override
  String get talkSad1 =>
      'Üzgün hissettiğini anlıyorum. Üzgün olmak normaldir. Ben buradayım, seni dinliyorum.';

  @override
  String get talkSad2 =>
      'Üzüldüğünü söylediğin için teşekkür ederim. İstersen neden üzüldüğünü anlatabilirsin. İstersen de birlikte nefes alalım.';

  @override
  String talkScared(Object offer) {
    return 'Korktuğunu söyledin. Şu an güvendesin. Ben buradayım. $offer';
  }

  @override
  String get talkAngry =>
      'Kızgın hissediyorsun. Kızmak da bir duygudur, sorun değil. Hadi birlikte yavaşça nefes alalım. Ellerini sıkıp bırakmak da iyi gelebilir.';

  @override
  String get talkRestVideo =>
      'Sakin bir video izleyebilir ya da gözlerini biraz kapatabilirsin.';

  @override
  String get talkRestEyes => 'Gözlerini biraz kapatabilirsin.';

  @override
  String talkTired(Object offer) {
    return 'Yorulmuşsun. Biraz dinlenmek çok iyi gelir. $offer';
  }

  @override
  String get talkHungry => 'Karnın acıkmış olabilir.';

  @override
  String get talkThirsty => 'Susamışsın. Su içmek iyi gelir.';

  @override
  String get talkToilet => 'Tuvalete gitmen gerekiyor.';

  @override
  String get talkHug =>
      'Sana kocaman, sıcacık bir sarılma gönderiyorum. Ailene sarılmak da çok iyi gelir.';

  @override
  String get talkMissFamily => 'Aileni özlemiş olabilirsin.';

  @override
  String get talkGames =>
      'Oyun oynamak çok güzel bir fikir! Oyunlar bölümüne gidebiliriz.';

  @override
  String get talkVideos =>
      'Birlikte bir video izleyebiliriz. Videolar bölümünde güzel videolar var.';

  @override
  String get talkCalmDown =>
      'Birlikte sakinleşelim. Yavaşça nefes alıp vereceğiz.';

  @override
  String get talkAskPlay => 'Birlikte oyun oynamak ister misin?';

  @override
  String get talkAskMore => 'Biraz daha anlatır mısın?';

  @override
  String get talkHappy1 =>
      'Bunu duyduğuma çok sevindim! Mutlu olduğunda ben de mutlu oluyorum. Bugün en çok neyi sevdin?';

  @override
  String talkHappy2(Object question) {
    return 'Ne güzel! Gülümsediğini hayal ediyorum. $question';
  }

  @override
  String get talkLove => 'Ben de seninle konuşmayı çok seviyorum.';

  @override
  String talkGreeting(Object name) {
    return 'Merhaba $name! Seni görmek çok güzel. Bugün nasılsın?';
  }

  @override
  String get talkWelcome => 'Rica ederim. Seninle konuşmak çok güzel.';

  @override
  String talkGoodbye(Object name) {
    return 'Hoşça kal $name. Ne zaman istersen buradayım.';
  }

  @override
  String get talkLetsStart => 'Harika. Hadi başlayalım.';

  @override
  String get talkWhatElse => 'Tamam. Başka ne anlatmak istersin?';

  @override
  String get talkUnknown1 => 'Seni dinliyorum. Biraz daha anlatır mısın?';

  @override
  String get talkUnknown2 =>
      'Anladım. Bunu bana söylediğin için teşekkür ederim. İstersen aşağıdaki resimlerden birini seçebilirsin.';

  @override
  String get talkUnknown3 =>
      'Seninle konuşmak çok güzel. Şu an nasıl hissediyorsun?';

  @override
  String get guideHello => 'Merhaba.';

  @override
  String guideHelloName(Object name) {
    return 'Merhaba $name.';
  }

  @override
  String get guideIAmHere => 'Ben Bulut. Yanındayım.';

  @override
  String get guideUntilFamily => 'Ailen gelene kadar birlikte vakit geçirelim.';

  @override
  String get guideWhatNow => 'Ne yapalım?';

  @override
  String get guideGlad => 'Bunu duyduğuma sevindim.';

  @override
  String get guideHeard => 'Seni duydum.';

  @override
  String get guideNoHurry => 'Acele yok. Ben buradayım.';

  @override
  String get guideQuietly => 'Ben sessizce yanındayım.';

  @override
  String get guideStory => 'Sana bir masal anlatayım. Dinlemen yeter.';

  @override
  String get guideOkay => 'Tamam, sorun değil.';

  @override
  String get videoHandsAbout => 'El yıkamanın adımlarını sırayla öğrenelim.';

  @override
  String get videoTeethAbout => 'Diş fırçalamayı adım adım yapalım.';

  @override
  String get videoFeelingsAbout =>
      'Mutlu, üzgün, kızgın, korkmuş ve sakin yüzleri tanıyalım.';

  @override
  String get videoBreathingAbout => 'Yavaş nefesle sakinleşmeyi öğrenelim.';

  @override
  String get videoHelloAbout => 'Biriyle karşılaşınca nasıl selam verebiliriz?';

  @override
  String get voiceHeard => 'dinlendi';
}
