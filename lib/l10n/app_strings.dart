import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_strings_en.dart';
import 'app_strings_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppStrings
/// returned by `AppStrings.of(context)`.
///
/// Applications need to include `AppStrings.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_strings.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppStrings.localizationsDelegates,
///   supportedLocales: AppStrings.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppStrings.supportedLocales
/// property.
abstract class AppStrings {
  AppStrings(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppStrings of(BuildContext context) {
    return Localizations.of<AppStrings>(context, AppStrings)!;
  }

  static const LocalizationsDelegate<AppStrings> delegate =
      _AppStringsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @copy.
  ///
  /// In tr, this message translates to:
  /// **'Kopyala'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In tr, this message translates to:
  /// **'Kopyalandı'**
  String get copied;

  /// No description provided for @password.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi göster'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi gizle'**
  String get hidePassword;

  /// No description provided for @saveFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedilemedi. İnternet bağlantınızı kontrol edin.'**
  String get saveFailed;

  /// No description provided for @loadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bilgiler alınamadı. İnternet bağlantınızı kontrol edin.'**
  String get loadFailed;

  /// No description provided for @whoWillUse.
  ///
  /// In tr, this message translates to:
  /// **'Kim kullanacak?'**
  String get whoWillUse;

  /// No description provided for @child.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk'**
  String get child;

  /// No description provided for @childCardDetail.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar, kartlar ve Yardım'**
  String get childCardDetail;

  /// No description provided for @parent.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn'**
  String get parent;

  /// No description provided for @parentCardSignIn.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yapın veya hesap oluşturun'**
  String get parentCardSignIn;

  /// No description provided for @parentCardUnlock.
  ///
  /// In tr, this message translates to:
  /// **'Face ID veya PIN ile açılır'**
  String get parentCardUnlock;

  /// No description provided for @parentCardPin.
  ///
  /// In tr, this message translates to:
  /// **'PIN ile açılır'**
  String get parentCardPin;

  /// No description provided for @whichChild.
  ///
  /// In tr, this message translates to:
  /// **'Hangi çocuk kullanacak?'**
  String get whichChild;

  /// No description provided for @childNeedsParent.
  ///
  /// In tr, this message translates to:
  /// **'Önce ebeveyn giriş yapmalı. Ebeveyn bölümünü seçip giriş yapın.'**
  String get childNeedsParent;

  /// No description provided for @noChildYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz çocuk eklenmemiş. Ebeveyn bölümünü seçip çocuğunuzu ekleyin.'**
  String get noChildYet;

  /// No description provided for @onePhoneHint.
  ///
  /// In tr, this message translates to:
  /// **'Tek telefon kullanıyorsanız kod gerekmez: geri dönüp Ebeveyn bölümünden giriş yapın.'**
  String get onePhoneHint;

  /// No description provided for @usePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyle gir'**
  String get usePassword;

  /// No description provided for @accountField.
  ///
  /// In tr, this message translates to:
  /// **'E-posta veya telefon'**
  String get accountField;

  /// No description provided for @accountInvalid.
  ///
  /// In tr, this message translates to:
  /// **'E-posta adresinizi veya cep telefonunuzu yazın.'**
  String get accountInvalid;

  /// No description provided for @signIn.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yap'**
  String get signIn;

  /// No description provided for @signUpPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınız yok mu? Kayıt olun'**
  String get signUpPrompt;

  /// No description provided for @signInAgain.
  ///
  /// In tr, this message translates to:
  /// **'Güvenliğiniz için yeniden giriş yapın. Ardından bu telefon için bir PIN belirleyeceksiniz.'**
  String get signInAgain;

  /// No description provided for @passwordMissing.
  ///
  /// In tr, this message translates to:
  /// **'Şifrenizi yazın.'**
  String get passwordMissing;

  /// No description provided for @sendCode.
  ///
  /// In tr, this message translates to:
  /// **'Kod gönder'**
  String get sendCode;

  /// No description provided for @smsInsteadOfPassword.
  ///
  /// In tr, this message translates to:
  /// **'Telefonla girerken şifre gerekmez; numaranıza 6 haneli bir kod göndeririz.'**
  String get smsInsteadOfPassword;

  /// No description provided for @codeSentTo.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlıysa 6 haneli bir kod gönderdik: {destination}. Kod 10 dakika geçerlidir.'**
  String codeSentTo(String destination);

  /// No description provided for @codeMissing.
  ///
  /// In tr, this message translates to:
  /// **'Size gönderilen 6 haneli kodu girin.'**
  String get codeMissing;

  /// No description provided for @resend.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar gönder'**
  String get resend;

  /// No description provided for @resendIn.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar gönder ({time})'**
  String resendIn(String time);

  /// No description provided for @changeAccount.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir e-posta veya telefon yaz'**
  String get changeAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi unuttum'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordIntro.
  ///
  /// In tr, this message translates to:
  /// **'E-postanıza bir bağlantı ya da telefonunuza 6 haneli bir kod göndeririz.'**
  String get forgotPasswordIntro;

  /// No description provided for @send.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get send;

  /// No description provided for @resetLinkSent.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlıysa {destination} adresine bir e-posta gönderdik.'**
  String resetLinkSent(String destination);

  /// No description provided for @resetLinkSteps.
  ///
  /// In tr, this message translates to:
  /// **'E-postadaki bağlantıya dokunun, açılan sayfada yeni şifrenizi yazın. Sonra buraya dönüp yeni şifrenizle giriş yapın.\n\nE-posta gelmediyse istenmeyen (spam) klasörüne bakın.'**
  String get resetLinkSteps;

  /// No description provided for @backToSignIn.
  ///
  /// In tr, this message translates to:
  /// **'Girişe dön'**
  String get backToSignIn;

  /// No description provided for @newPassword.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre'**
  String get newPassword;

  /// No description provided for @newPasswordAgain.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre (tekrar)'**
  String get newPasswordAgain;

  /// No description provided for @passwordRule.
  ///
  /// In tr, this message translates to:
  /// **'En az 8 karakter; en az bir harf ve bir rakam'**
  String get passwordRule;

  /// No description provided for @passwordsDiffer.
  ///
  /// In tr, this message translates to:
  /// **'Şifreler aynı değil.'**
  String get passwordsDiffer;

  /// No description provided for @changePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi değiştir'**
  String get changePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In tr, this message translates to:
  /// **'Şifreniz değiştirildi'**
  String get passwordChanged;

  /// No description provided for @passwordChangedDetail.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifrenizle giriş yapabilirsiniz.'**
  String get passwordChangedDetail;

  /// No description provided for @neverShareCode.
  ///
  /// In tr, this message translates to:
  /// **'Güvenliğiniz için kodu kimseyle paylaşmayın; biz hiçbir zaman kodunuzu sormayız.'**
  String get neverShareCode;

  /// No description provided for @useAnotherAccount.
  ///
  /// In tr, this message translates to:
  /// **'Başka hesapla giriş yap'**
  String get useAnotherAccount;

  /// No description provided for @useAnotherAccountTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başka hesapla giriş yapılsın mı?'**
  String get useAnotherAccountTitle;

  /// No description provided for @useAnotherAccountMessage.
  ///
  /// In tr, this message translates to:
  /// **'Bu hesaptan çıkış yapılır ve giriş ekranı açılır.'**
  String get useAnotherAccountMessage;

  /// No description provided for @signOut.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yap'**
  String get signOut;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @sectionsTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğunuz hangi bölümleri kullanabilsin?'**
  String get sectionsTitle;

  /// No description provided for @sectionOpen.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get sectionOpen;

  /// No description provided for @sectionClosed.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı · çocuk ekranında görünmez'**
  String get sectionClosed;

  /// No description provided for @walkieClosed.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı · yalnızca siz çağırınca ve Yardım\'dan açılır'**
  String get walkieClosed;

  /// No description provided for @savedAllOpen.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi. Bütün bölümler açık.'**
  String get savedAllOpen;

  /// No description provided for @savedClosed.
  ///
  /// In tr, this message translates to:
  /// **'Kaydedildi. Kapalı: {sections}'**
  String savedClosed(String sections);

  /// No description provided for @nothingChanged.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklik yapınca Kaydet açılır.'**
  String get nothingChanged;

  /// No description provided for @pickTime.
  ///
  /// In tr, this message translates to:
  /// **'Saat seç'**
  String get pickTime;

  /// No description provided for @done.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get done;

  /// No description provided for @clearTime.
  ///
  /// In tr, this message translates to:
  /// **'Saati kaldır'**
  String get clearTime;

  /// No description provided for @timeOptional.
  ///
  /// In tr, this message translates to:
  /// **'Saat (isteğe bağlı)'**
  String get timeOptional;

  /// No description provided for @emoji.
  ///
  /// In tr, this message translates to:
  /// **'Emoji'**
  String get emoji;

  /// No description provided for @emojiHint.
  ///
  /// In tr, this message translates to:
  /// **'Klavyenizden bir emoji yazın ya da aşağıdan seçin.'**
  String get emojiHint;

  /// No description provided for @reportGames.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar tek tek'**
  String get reportGames;

  /// No description provided for @reportNoGames.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta kaydedilen oyun yok.'**
  String get reportNoGames;

  /// No description provided for @reportTimeline.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman ne yaptı?'**
  String get reportTimeline;

  /// No description provided for @reportPlays.
  ///
  /// In tr, this message translates to:
  /// **'{count} kez oynadı'**
  String reportPlays(int count);

  /// No description provided for @reportCompleted.
  ///
  /// In tr, this message translates to:
  /// **'{count} kez bitirdi'**
  String reportCompleted(int count);

  /// No description provided for @reportAnswers.
  ///
  /// In tr, this message translates to:
  /// **'{correct} doğru, {wrong} yanlış'**
  String reportAnswers(int correct, int wrong);

  /// No description provided for @reportPairs.
  ///
  /// In tr, this message translates to:
  /// **'{pairs} eş, {tries} denemede'**
  String reportPairs(int pairs, int tries);

  /// No description provided for @reportFinished.
  ///
  /// In tr, this message translates to:
  /// **'sonuna kadar oynadı'**
  String get reportFinished;

  /// No description provided for @reportLeft.
  ///
  /// In tr, this message translates to:
  /// **'yarıda bıraktı'**
  String get reportLeft;

  /// No description provided for @reportStarted.
  ///
  /// In tr, this message translates to:
  /// **'Başladı: {time}'**
  String reportStarted(String time);

  /// No description provided for @reportEnded.
  ///
  /// In tr, this message translates to:
  /// **'Çıktı: {time}'**
  String reportEnded(String time);

  /// No description provided for @reportMistakes.
  ///
  /// In tr, this message translates to:
  /// **'Yanlış yaptığı sorular'**
  String get reportMistakes;

  /// No description provided for @reportMistake.
  ///
  /// In tr, this message translates to:
  /// **'{question} → {picked} seçti (doğrusu: {expected})'**
  String reportMistake(String question, String picked, String expected);

  /// No description provided for @reportNoMistakes.
  ///
  /// In tr, this message translates to:
  /// **'Hiç yanlış yapmadı'**
  String get reportNoMistakes;

  /// No description provided for @reportOldRecord.
  ///
  /// In tr, this message translates to:
  /// **'Eski kayıt: hangi oyun olduğu yazmıyor'**
  String get reportOldRecord;

  /// No description provided for @reportTimesMistaken.
  ///
  /// In tr, this message translates to:
  /// **'{mistake} · {count} kez'**
  String reportTimesMistaken(String mistake, int count);

  /// No description provided for @breakOutside.
  ///
  /// In tr, this message translates to:
  /// **'Şu an dışarıdasın.\nDönünce oyunlar yine açılacak.'**
  String get breakOutside;

  /// No description provided for @routeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yol tarifi'**
  String get routeTitle;

  /// No description provided for @routeDrive.
  ///
  /// In tr, this message translates to:
  /// **'Arabayla'**
  String get routeDrive;

  /// No description provided for @routeWalk.
  ///
  /// In tr, this message translates to:
  /// **'Yürüyerek'**
  String get routeWalk;

  /// No description provided for @routeSummary.
  ///
  /// In tr, this message translates to:
  /// **'{distance} · {arrival} gibi varırsınız'**
  String routeSummary(String distance, String arrival);

  /// No description provided for @routeNoAccess.
  ///
  /// In tr, this message translates to:
  /// **'Yol tarifi için konumunuz gerekiyor. iPhone Ayarları\'nda Otizm Destek → Konum bölümünden \"Uygulamayı Kullanırken\"i seçin.'**
  String get routeNoAccess;

  /// No description provided for @routeFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yol tarifi alınamadı. İnterneti kontrol edip tekrar deneyin.'**
  String get routeFailed;

  /// No description provided for @routeNear.
  ///
  /// In tr, this message translates to:
  /// **'{name} yakınınızda görünüyor.'**
  String routeNear(String name);

  /// No description provided for @routeNoChild.
  ///
  /// In tr, this message translates to:
  /// **'{name} için konum henüz gelmedi.'**
  String routeNoChild(String name);

  /// No description provided for @routeVoice.
  ///
  /// In tr, this message translates to:
  /// **'Apple Haritalar\'da sesli yol tarifi'**
  String get routeVoice;

  /// No description provided for @routeChildSeen.
  ///
  /// In tr, this message translates to:
  /// **'{name} · konum {ago}'**
  String routeChildSeen(String name, String ago);

  /// No description provided for @tryAgain.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get tryAgain;

  /// No description provided for @openSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarları aç'**
  String get openSettings;

  /// No description provided for @mapEnlarge.
  ///
  /// In tr, this message translates to:
  /// **'Haritayı büyüt'**
  String get mapEnlarge;

  /// No description provided for @atPlace.
  ///
  /// In tr, this message translates to:
  /// **'{place} bölgesinde'**
  String atPlace(String place);

  /// No description provided for @outsidePlaces.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı yerlerin dışında'**
  String get outsidePlaces;

  /// No description provided for @outsideLocked.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı yerin dışında · oyun, video ve sohbet kilitli'**
  String get outsideLocked;

  /// No description provided for @placesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı yerler'**
  String get placesTitle;

  /// No description provided for @placesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Ev veya okul gibi yerleri kaydedin; çocuğunuz çıkınca haber alın, isterseniz dışarıdayken oyunları kilitleyin.'**
  String get placesEmpty;

  /// No description provided for @placesNeedLocation.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğun telefonundan konum gelmediği için haber ve kilit şu an çalışmıyor.'**
  String get placesNeedLocation;

  /// No description provided for @placeAdd.
  ///
  /// In tr, this message translates to:
  /// **'Yer ekle'**
  String get placeAdd;

  /// No description provided for @placeEdit.
  ///
  /// In tr, this message translates to:
  /// **'Yeri düzenle'**
  String get placeEdit;

  /// No description provided for @placeDelete.
  ///
  /// In tr, this message translates to:
  /// **'Yeri sil'**
  String get placeDelete;

  /// No description provided for @placeDeleteAsk.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" silinsin mi?'**
  String placeDeleteAsk(String name);

  /// No description provided for @placeDeleteDetail.
  ///
  /// In tr, this message translates to:
  /// **'Bu yerle ilgili haber ve kilit de kalkar.'**
  String get placeDeleteDetail;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @placeName.
  ///
  /// In tr, this message translates to:
  /// **'Yerin adı'**
  String get placeName;

  /// No description provided for @placeNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Ev, okul, anneanne…'**
  String get placeNameHint;

  /// No description provided for @placeSearch.
  ///
  /// In tr, this message translates to:
  /// **'Adres veya yer ara'**
  String get placeSearch;

  /// No description provided for @placeNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Bu ada veya adrese uyan yer bulunamadı.'**
  String get placeNotFound;

  /// No description provided for @placeTapMap.
  ///
  /// In tr, this message translates to:
  /// **'Yeri değiştirmek için haritaya dokunun.'**
  String get placeTapMap;

  /// No description provided for @placeChildHere.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğun yeri'**
  String get placeChildHere;

  /// No description provided for @placeMeHere.
  ///
  /// In tr, this message translates to:
  /// **'Benim yerim'**
  String get placeMeHere;

  /// No description provided for @placeRadius.
  ///
  /// In tr, this message translates to:
  /// **'Alan: {radius} m'**
  String placeRadius(int radius);

  /// No description provided for @placeRadiusHint.
  ///
  /// In tr, this message translates to:
  /// **'Telefonun konumu şehirde 30–50 metre şaşabilir; küçük alan yanlış haber verebilir.'**
  String get placeRadiusHint;

  /// No description provided for @placeNotifyExit.
  ///
  /// In tr, this message translates to:
  /// **'Çıkınca haber ver'**
  String get placeNotifyExit;

  /// No description provided for @placeNotifyEnter.
  ///
  /// In tr, this message translates to:
  /// **'Girince haber ver'**
  String get placeNotifyEnter;

  /// No description provided for @placeLock.
  ///
  /// In tr, this message translates to:
  /// **'Dışarıdayken uygulamayı kilitle'**
  String get placeLock;

  /// No description provided for @placeLockDetail.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar, videolar ve Bulut ile sohbet kapanır; dönünce kendiliğinden açılır. Yardım, Telsiz, Kartlar, Günüm ve Sakinleş hep açık kalır.'**
  String get placeLockDetail;

  /// No description provided for @placeSaved.
  ///
  /// In tr, this message translates to:
  /// **'{name} kaydedildi'**
  String placeSaved(String name);

  /// No description provided for @placeInfoRadius.
  ///
  /// In tr, this message translates to:
  /// **'{radius} m'**
  String placeInfoRadius(int radius);

  /// No description provided for @placeInfoExit.
  ///
  /// In tr, this message translates to:
  /// **'çıkınca haber'**
  String get placeInfoExit;

  /// No description provided for @placeInfoEnter.
  ///
  /// In tr, this message translates to:
  /// **'girince haber'**
  String get placeInfoEnter;

  /// No description provided for @placeInfoLock.
  ///
  /// In tr, this message translates to:
  /// **'dışarıdayken kilitli'**
  String get placeInfoLock;

  /// No description provided for @movesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Son hareketler'**
  String get movesTitle;

  /// No description provided for @movesEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir hareket yok.'**
  String get movesEmpty;

  /// No description provided for @moveNotice.
  ///
  /// In tr, this message translates to:
  /// **'Hareket edince haber ver'**
  String get moveNotice;

  /// No description provided for @moveNoticeDetail.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlı yerlerin dışında 100 metreden fazla yer değiştirirse, en çok 10 dakikada bir. Uygulama ekrandayken gelmez.'**
  String get moveNoticeDetail;

  /// No description provided for @eventLeft.
  ///
  /// In tr, this message translates to:
  /// **'{place} bölgesinden çıktı'**
  String eventLeft(String place);

  /// No description provided for @eventEntered.
  ///
  /// In tr, this message translates to:
  /// **'{place} bölgesine girdi'**
  String eventEntered(String place);

  /// No description provided for @eventMoved.
  ///
  /// In tr, this message translates to:
  /// **'{distance} yer değiştirdi'**
  String eventMoved(String distance);

  /// No description provided for @eventTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name}, {event}'**
  String eventTitle(String name, String event);

  /// No description provided for @eventMovedTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name} hareket ediyor'**
  String eventMovedTitle(String name);

  /// No description provided for @eventBody.
  ///
  /// In tr, this message translates to:
  /// **'Yerini Konum sekmesinde görebilirsiniz.'**
  String get eventBody;

  /// No description provided for @eventBodyLocked.
  ///
  /// In tr, this message translates to:
  /// **'Oyun, video ve sohbet dönene kadar kapandı.'**
  String get eventBodyLocked;

  /// No description provided for @seeLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konuma bak'**
  String get seeLocation;

  /// No description provided for @awayTitle.
  ///
  /// In tr, this message translates to:
  /// **'Siz yokken'**
  String get awayTitle;

  /// No description provided for @awayMore.
  ///
  /// In tr, this message translates to:
  /// **'ve {count} hareket daha'**
  String awayMore(int count);

  /// No description provided for @ok.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get ok;

  /// No description provided for @calmSpeaking.
  ///
  /// In tr, this message translates to:
  /// **'Bulut konuşuyor'**
  String get calmSpeaking;

  /// No description provided for @calmListening.
  ///
  /// In tr, this message translates to:
  /// **'Seni dinliyorum'**
  String get calmListening;

  /// No description provided for @calmHeard.
  ///
  /// In tr, this message translates to:
  /// **'Sen: {words}'**
  String calmHeard(String words);

  /// No description provided for @calmTouchPicture.
  ///
  /// In tr, this message translates to:
  /// **'Bir resme dokunabilirsin'**
  String get calmTouchPicture;

  /// No description provided for @calmTapToTalk.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmak için dokun'**
  String get calmTapToTalk;

  /// No description provided for @calmReplay.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dinle'**
  String get calmReplay;

  /// No description provided for @calmHintQuiet.
  ///
  /// In tr, this message translates to:
  /// **'Susması için dokun'**
  String get calmHintQuiet;

  /// No description provided for @calmHintWake.
  ///
  /// In tr, this message translates to:
  /// **'Konuşması için dokun'**
  String get calmHintWake;

  /// No description provided for @calmBreatheIn.
  ///
  /// In tr, this message translates to:
  /// **'Burnundan nefes al'**
  String get calmBreatheIn;

  /// No description provided for @calmBreatheOut.
  ///
  /// In tr, this message translates to:
  /// **'Ağzından yavaşça ver'**
  String get calmBreatheOut;

  /// No description provided for @calmBreatheStill.
  ///
  /// In tr, this message translates to:
  /// **'Yavaşça nefes al ve ver'**
  String get calmBreatheStill;

  /// No description provided for @childAdd.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk ekle'**
  String get childAdd;

  /// No description provided for @childEdit.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk profili'**
  String get childEdit;

  /// No description provided for @childEditAction.
  ///
  /// In tr, this message translates to:
  /// **'Profili düzenle'**
  String get childEditAction;

  /// No description provided for @childrenTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çocuklar'**
  String get childrenTitle;

  /// No description provided for @childName.
  ///
  /// In tr, this message translates to:
  /// **'Adı'**
  String get childName;

  /// No description provided for @childAge.
  ///
  /// In tr, this message translates to:
  /// **'Yaşı: {age}'**
  String childAge(int age);

  /// No description provided for @childYears.
  ///
  /// In tr, this message translates to:
  /// **'{age} yaş'**
  String childYears(int age);

  /// No description provided for @childPicture.
  ///
  /// In tr, this message translates to:
  /// **'Profil resmi'**
  String get childPicture;

  /// No description provided for @childSaveAndPair.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet ve eşleştirme kodu al'**
  String get childSaveAndPair;

  /// No description provided for @childSaved.
  ///
  /// In tr, this message translates to:
  /// **'Profil kaydedildi'**
  String get childSaved;

  /// No description provided for @interests.
  ///
  /// In tr, this message translates to:
  /// **'İlgi alanları'**
  String get interests;

  /// No description provided for @interestsHint.
  ///
  /// In tr, this message translates to:
  /// **'\"Aynısını Bul\" oyununda bu resimler daha sık çıkar.'**
  String get interestsHint;

  /// No description provided for @interestsPick.
  ///
  /// In tr, this message translates to:
  /// **'İlgi alanı seç'**
  String get interestsPick;

  /// No description provided for @interestsSearch.
  ///
  /// In tr, this message translates to:
  /// **'Ara veya kendin yaz'**
  String get interestsSearch;

  /// No description provided for @interestsAddOwn.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" ekle'**
  String interestsAddOwn(String name);

  /// No description provided for @interestsNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Listede yok. Kendiniz ekleyebilirsiniz.'**
  String get interestsNotFound;

  /// No description provided for @interestsFull.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {count} ilgi alanı seçilebilir.'**
  String interestsFull(int count);

  /// No description provided for @interestsDone.
  ///
  /// In tr, this message translates to:
  /// **'Tamam ({count})'**
  String interestsDone(int count);

  /// No description provided for @clearSearch.
  ///
  /// In tr, this message translates to:
  /// **'Aramayı temizle'**
  String get clearSearch;

  /// No description provided for @leaveTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetmeden çıkılsın mı?'**
  String get leaveTitle;

  /// No description provided for @leaveMessage.
  ///
  /// In tr, this message translates to:
  /// **'Yaptığınız değişiklikler kaybolacak.'**
  String get leaveMessage;

  /// No description provided for @leaveConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetmeden çık'**
  String get leaveConfirm;

  /// No description provided for @leaveStay.
  ///
  /// In tr, this message translates to:
  /// **'Düzenlemeye dön'**
  String get leaveStay;

  /// No description provided for @mobilePhone.
  ///
  /// In tr, this message translates to:
  /// **'Cep telefonu'**
  String get mobilePhone;

  /// No description provided for @copyAddress.
  ///
  /// In tr, this message translates to:
  /// **'Adresi kopyala'**
  String get copyAddress;
}

class _AppStringsDelegate extends LocalizationsDelegate<AppStrings> {
  const _AppStringsDelegate();

  @override
  Future<AppStrings> load(Locale locale) {
    return SynchronousFuture<AppStrings>(lookupAppStrings(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppStringsDelegate old) => false;
}

AppStrings lookupAppStrings(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppStringsEn();
    case 'tr':
      return AppStringsTr();
  }

  throw FlutterError(
    'AppStrings.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
