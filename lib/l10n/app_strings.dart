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

  /// No description provided for @alertTapHint.
  ///
  /// In tr, this message translates to:
  /// **'{time} · Dokunun'**
  String alertTapHint(String time);

  /// No description provided for @percent.
  ///
  /// In tr, this message translates to:
  /// **'%{value}'**
  String percent(int value);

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
  /// **'Yol tarifi için konumunuz gerekiyor. iPhone Ayarları\'nda Autism Support → Konum bölümünden \"Uygulamayı Kullanırken\"i seçin.'**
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

  /// No description provided for @sectionCompanion.
  ///
  /// In tr, this message translates to:
  /// **'Konuşalım'**
  String get sectionCompanion;

  /// No description provided for @sectionGames.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar'**
  String get sectionGames;

  /// No description provided for @sectionVideos.
  ///
  /// In tr, this message translates to:
  /// **'Videolar'**
  String get sectionVideos;

  /// No description provided for @sectionSchedule.
  ///
  /// In tr, this message translates to:
  /// **'Günüm'**
  String get sectionSchedule;

  /// No description provided for @sectionCards.
  ///
  /// In tr, this message translates to:
  /// **'Kartlar'**
  String get sectionCards;

  /// No description provided for @sectionCalm.
  ///
  /// In tr, this message translates to:
  /// **'Sakinleş'**
  String get sectionCalm;

  /// No description provided for @moodHappy.
  ///
  /// In tr, this message translates to:
  /// **'Mutlu'**
  String get moodHappy;

  /// No description provided for @moodCalm.
  ///
  /// In tr, this message translates to:
  /// **'Sakin'**
  String get moodCalm;

  /// No description provided for @moodSad.
  ///
  /// In tr, this message translates to:
  /// **'Üzgün'**
  String get moodSad;

  /// No description provided for @moodAngry.
  ///
  /// In tr, this message translates to:
  /// **'Kızgın'**
  String get moodAngry;

  /// No description provided for @moodScared.
  ///
  /// In tr, this message translates to:
  /// **'Korkmuş'**
  String get moodScared;

  /// No description provided for @moodTired.
  ///
  /// In tr, this message translates to:
  /// **'Yorgun'**
  String get moodTired;

  /// No description provided for @actionGames.
  ///
  /// In tr, this message translates to:
  /// **'Oyun oynayalım'**
  String get actionGames;

  /// No description provided for @actionVideos.
  ///
  /// In tr, this message translates to:
  /// **'Video izleyelim'**
  String get actionVideos;

  /// No description provided for @actionTalkToFamily.
  ///
  /// In tr, this message translates to:
  /// **'Ailemle konuşayım'**
  String get actionTalkToFamily;

  /// No description provided for @actionHelp.
  ///
  /// In tr, this message translates to:
  /// **'Yardım iste'**
  String get actionHelp;

  /// No description provided for @gameMatch.
  ///
  /// In tr, this message translates to:
  /// **'Aynısını Bul'**
  String get gameMatch;

  /// No description provided for @gameMatchHint.
  ///
  /// In tr, this message translates to:
  /// **'Aynı resmi bul'**
  String get gameMatchHint;

  /// No description provided for @gameMatchSkill.
  ///
  /// In tr, this message translates to:
  /// **'Görsel dikkat'**
  String get gameMatchSkill;

  /// No description provided for @gameMatchAsk.
  ///
  /// In tr, this message translates to:
  /// **'Aynısını bul'**
  String get gameMatchAsk;

  /// No description provided for @gameColors.
  ///
  /// In tr, this message translates to:
  /// **'Renkler'**
  String get gameColors;

  /// No description provided for @gameColorsHint.
  ///
  /// In tr, this message translates to:
  /// **'Rengi eşleştir'**
  String get gameColorsHint;

  /// No description provided for @gameColorsSkill.
  ///
  /// In tr, this message translates to:
  /// **'Renk tanıma'**
  String get gameColorsSkill;

  /// No description provided for @gameColorsAsk.
  ///
  /// In tr, this message translates to:
  /// **'{color} olanı bul'**
  String gameColorsAsk(Object color);

  /// No description provided for @gameEmotions.
  ///
  /// In tr, this message translates to:
  /// **'Duygular'**
  String get gameEmotions;

  /// No description provided for @gameEmotionsHint.
  ///
  /// In tr, this message translates to:
  /// **'Duyguyu bul'**
  String get gameEmotionsHint;

  /// No description provided for @gameEmotionsSkill.
  ///
  /// In tr, this message translates to:
  /// **'Duygu tanıma'**
  String get gameEmotionsSkill;

  /// No description provided for @gameEmotionsAsk.
  ///
  /// In tr, this message translates to:
  /// **'{mood} olan yüzü bul'**
  String gameEmotionsAsk(Object mood);

  /// No description provided for @gameCounting.
  ///
  /// In tr, this message translates to:
  /// **'Sayalım'**
  String get gameCounting;

  /// No description provided for @gameCountingHint.
  ///
  /// In tr, this message translates to:
  /// **'Kaç tane olduğunu say'**
  String get gameCountingHint;

  /// No description provided for @gameCountingSkill.
  ///
  /// In tr, this message translates to:
  /// **'Sayma'**
  String get gameCountingSkill;

  /// No description provided for @gameSequence.
  ///
  /// In tr, this message translates to:
  /// **'Sırala'**
  String get gameSequence;

  /// No description provided for @gameSequenceHint.
  ///
  /// In tr, this message translates to:
  /// **'Adımları sırayla diz'**
  String get gameSequenceHint;

  /// No description provided for @gameSequenceSkill.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama ve rutin'**
  String get gameSequenceSkill;

  /// No description provided for @gameSequenceStep.
  ///
  /// In tr, this message translates to:
  /// **'{title}: {step}. adım'**
  String gameSequenceStep(Object title, Object step);

  /// No description provided for @gameMemory.
  ///
  /// In tr, this message translates to:
  /// **'Hafıza'**
  String get gameMemory;

  /// No description provided for @gameMemoryHint.
  ///
  /// In tr, this message translates to:
  /// **'Eş kartları bul'**
  String get gameMemoryHint;

  /// No description provided for @gameMemorySkill.
  ///
  /// In tr, this message translates to:
  /// **'Görsel hafıza'**
  String get gameMemorySkill;

  /// No description provided for @colorRed.
  ///
  /// In tr, this message translates to:
  /// **'Kırmızı'**
  String get colorRed;

  /// No description provided for @colorBlue.
  ///
  /// In tr, this message translates to:
  /// **'Mavi'**
  String get colorBlue;

  /// No description provided for @colorGreen.
  ///
  /// In tr, this message translates to:
  /// **'Yeşil'**
  String get colorGreen;

  /// No description provided for @colorYellow.
  ///
  /// In tr, this message translates to:
  /// **'Sarı'**
  String get colorYellow;

  /// No description provided for @colorOrange.
  ///
  /// In tr, this message translates to:
  /// **'Turuncu'**
  String get colorOrange;

  /// No description provided for @colorPurple.
  ///
  /// In tr, this message translates to:
  /// **'Mor'**
  String get colorPurple;

  /// No description provided for @countApples.
  ///
  /// In tr, this message translates to:
  /// **'Kaç tane elma var?'**
  String get countApples;

  /// No description provided for @countStars.
  ///
  /// In tr, this message translates to:
  /// **'Kaç tane yıldız var?'**
  String get countStars;

  /// No description provided for @countFish.
  ///
  /// In tr, this message translates to:
  /// **'Kaç tane balık var?'**
  String get countFish;

  /// No description provided for @countBalloons.
  ///
  /// In tr, this message translates to:
  /// **'Kaç tane balon var?'**
  String get countBalloons;

  /// No description provided for @countFlowers.
  ///
  /// In tr, this message translates to:
  /// **'Kaç tane çiçek var?'**
  String get countFlowers;

  /// No description provided for @countCars.
  ///
  /// In tr, this message translates to:
  /// **'Kaç tane araba var?'**
  String get countCars;

  /// No description provided for @routineHands.
  ///
  /// In tr, this message translates to:
  /// **'Ellerimizi yıkayalım'**
  String get routineHands;

  /// No description provided for @stepWet.
  ///
  /// In tr, this message translates to:
  /// **'Islat'**
  String get stepWet;

  /// No description provided for @stepSoap.
  ///
  /// In tr, this message translates to:
  /// **'Sabunla'**
  String get stepSoap;

  /// No description provided for @stepRub.
  ///
  /// In tr, this message translates to:
  /// **'Ov'**
  String get stepRub;

  /// No description provided for @stepRinse.
  ///
  /// In tr, this message translates to:
  /// **'Durula'**
  String get stepRinse;

  /// No description provided for @stepDry.
  ///
  /// In tr, this message translates to:
  /// **'Kurula'**
  String get stepDry;

  /// No description provided for @routineTeeth.
  ///
  /// In tr, this message translates to:
  /// **'Dişlerimizi fırçalayalım'**
  String get routineTeeth;

  /// No description provided for @stepTakeBrush.
  ///
  /// In tr, this message translates to:
  /// **'Fırçayı al'**
  String get stepTakeBrush;

  /// No description provided for @stepPaste.
  ///
  /// In tr, this message translates to:
  /// **'Macun sür'**
  String get stepPaste;

  /// No description provided for @stepBrush.
  ///
  /// In tr, this message translates to:
  /// **'Fırçala'**
  String get stepBrush;

  /// No description provided for @stepRinseMouth.
  ///
  /// In tr, this message translates to:
  /// **'Çalkala'**
  String get stepRinseMouth;

  /// No description provided for @routineDress.
  ///
  /// In tr, this message translates to:
  /// **'Giyinelim'**
  String get routineDress;

  /// No description provided for @stepShirt.
  ///
  /// In tr, this message translates to:
  /// **'Tişört'**
  String get stepShirt;

  /// No description provided for @stepTrousers.
  ///
  /// In tr, this message translates to:
  /// **'Pantolon'**
  String get stepTrousers;

  /// No description provided for @stepSocks.
  ///
  /// In tr, this message translates to:
  /// **'Çorap'**
  String get stepSocks;

  /// No description provided for @stepShoes.
  ///
  /// In tr, this message translates to:
  /// **'Ayakkabı'**
  String get stepShoes;

  /// No description provided for @routineSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku zamanı'**
  String get routineSleep;

  /// No description provided for @stepBath.
  ///
  /// In tr, this message translates to:
  /// **'Banyo'**
  String get stepBath;

  /// No description provided for @stepPyjamas.
  ///
  /// In tr, this message translates to:
  /// **'Pijama'**
  String get stepPyjamas;

  /// No description provided for @stepStory.
  ///
  /// In tr, this message translates to:
  /// **'Masal'**
  String get stepStory;

  /// No description provided for @stepSleep.
  ///
  /// In tr, this message translates to:
  /// **'Uyku'**
  String get stepSleep;

  /// No description provided for @cardMe.
  ///
  /// In tr, this message translates to:
  /// **'Ben'**
  String get cardMe;

  /// No description provided for @cardWant.
  ///
  /// In tr, this message translates to:
  /// **'İstiyorum'**
  String get cardWant;

  /// No description provided for @cardDontWant.
  ///
  /// In tr, this message translates to:
  /// **'İstemiyorum'**
  String get cardDontWant;

  /// No description provided for @cardWater.
  ///
  /// In tr, this message translates to:
  /// **'Su'**
  String get cardWater;

  /// No description provided for @cardFood.
  ///
  /// In tr, this message translates to:
  /// **'Yemek'**
  String get cardFood;

  /// No description provided for @cardToilet.
  ///
  /// In tr, this message translates to:
  /// **'Tuvalet'**
  String get cardToilet;

  /// No description provided for @cardPlay.
  ///
  /// In tr, this message translates to:
  /// **'Oyun'**
  String get cardPlay;

  /// No description provided for @cardBreak.
  ///
  /// In tr, this message translates to:
  /// **'Mola'**
  String get cardBreak;

  /// No description provided for @cardYes.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get cardYes;

  /// No description provided for @cardNo.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get cardNo;

  /// No description provided for @cardMum.
  ///
  /// In tr, this message translates to:
  /// **'Anne'**
  String get cardMum;

  /// No description provided for @cardDad.
  ///
  /// In tr, this message translates to:
  /// **'Baba'**
  String get cardDad;

  /// No description provided for @cardHurts.
  ///
  /// In tr, this message translates to:
  /// **'Acıyor'**
  String get cardHurts;

  /// No description provided for @cardGoHome.
  ///
  /// In tr, this message translates to:
  /// **'Eve gitmek'**
  String get cardGoHome;

  /// No description provided for @videoHands.
  ///
  /// In tr, this message translates to:
  /// **'Ellerimizi Yıkayalım'**
  String get videoHands;

  /// No description provided for @videoTeeth.
  ///
  /// In tr, this message translates to:
  /// **'Dişlerimizi Fırçalayalım'**
  String get videoTeeth;

  /// No description provided for @videoFeelings.
  ///
  /// In tr, this message translates to:
  /// **'Duygularımızı Tanıyalım'**
  String get videoFeelings;

  /// No description provided for @videoBreathing.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte Nefes Alalım'**
  String get videoBreathing;

  /// No description provided for @videoHello.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba Demek'**
  String get videoHello;

  /// No description provided for @skillSelfCare.
  ///
  /// In tr, this message translates to:
  /// **'Öz bakım'**
  String get skillSelfCare;

  /// No description provided for @skillCalming.
  ///
  /// In tr, this message translates to:
  /// **'Sakinleşme'**
  String get skillCalming;

  /// No description provided for @skillSocial.
  ///
  /// In tr, this message translates to:
  /// **'Sosyal beceri'**
  String get skillSocial;

  /// No description provided for @timeJustNow.
  ///
  /// In tr, this message translates to:
  /// **'az önce'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk önce'**
  String timeMinutesAgo(Object minutes);

  /// No description provided for @timeHoursAgo.
  ///
  /// In tr, this message translates to:
  /// **'{hours} sa önce'**
  String timeHoursAgo(Object hours);

  /// No description provided for @timeDaysAgo.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün önce'**
  String timeDaysAgo(int days);

  /// No description provided for @timeHours.
  ///
  /// In tr, this message translates to:
  /// **'{hours} sa'**
  String timeHours(Object hours);

  /// No description provided for @timeHoursMinutes.
  ///
  /// In tr, this message translates to:
  /// **'{hours} sa {minutes} dk'**
  String timeHoursMinutes(Object hours, Object minutes);

  /// No description provided for @timeSeconds.
  ///
  /// In tr, this message translates to:
  /// **'{seconds} sn'**
  String timeSeconds(Object seconds);

  /// No description provided for @timeMinutesSeconds.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk {seconds} sn'**
  String timeMinutesSeconds(Object minutes, Object seconds);

  /// No description provided for @yesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get yesterday;

  /// No description provided for @monthNames.
  ///
  /// In tr, this message translates to:
  /// **'Oca Şub Mar Nis May Haz Tem Ağu Eyl Eki Kas Ara'**
  String get monthNames;

  /// No description provided for @weekdayNames.
  ///
  /// In tr, this message translates to:
  /// **'Pzt Sal Çar Per Cum Cmt Paz'**
  String get weekdayNames;

  /// No description provided for @dayAndMonth.
  ///
  /// In tr, this message translates to:
  /// **'{day} {month}'**
  String dayAndMonth(Object day, Object month);

  /// No description provided for @locationUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Güncellendi: {ago} ({time})'**
  String locationUpdated(Object ago, Object time);

  /// No description provided for @helpNoLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konum henüz gelmedi.'**
  String get helpNoLocation;

  /// No description provided for @helpLocationAt.
  ///
  /// In tr, this message translates to:
  /// **'Konum: {ago}'**
  String helpLocationAt(Object ago);

  /// No description provided for @helpTellChild.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğunuza gördüğünüzü bildirin; ekranında \"Ailen geliyor\" yazacak.'**
  String get helpTellChild;

  /// No description provided for @holdToTalk.
  ///
  /// In tr, this message translates to:
  /// **'Basılı tut ve konuş'**
  String get holdToTalk;

  /// No description provided for @youAreTalking.
  ///
  /// In tr, this message translates to:
  /// **'Konuşuyorsun… bırakınca biter'**
  String get youAreTalking;

  /// No description provided for @walkieOpeningNow.
  ///
  /// In tr, this message translates to:
  /// **'Telsiz açılıyor…'**
  String get walkieOpeningNow;

  /// No description provided for @connectionNone.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kurulamadı'**
  String get connectionNone;

  /// No description provided for @walkieNoMic.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon izni yok · yalnızca dinleyebilirsin (Ayarlar → Autism Support → Mikrofon)'**
  String get walkieNoMic;

  /// No description provided for @pinSet.
  ///
  /// In tr, this message translates to:
  /// **'PIN\'inizi belirleyin'**
  String get pinSet;

  /// No description provided for @parentAreaReason.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn alanına geçmek için kimliğinizi doğrulayın'**
  String get parentAreaReason;

  /// No description provided for @language.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @languageHint.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama, Bulut ve videolar bu dilde konuşur. Bu telefon için geçerlidir.'**
  String get languageHint;

  /// No description provided for @sayImSad.
  ///
  /// In tr, this message translates to:
  /// **'Üzgünüm'**
  String get sayImSad;

  /// No description provided for @sayImHappy.
  ///
  /// In tr, this message translates to:
  /// **'Mutluyum'**
  String get sayImHappy;

  /// No description provided for @sayImScared.
  ///
  /// In tr, this message translates to:
  /// **'Korkuyorum'**
  String get sayImScared;

  /// No description provided for @sayImAngry.
  ///
  /// In tr, this message translates to:
  /// **'Kızgınım'**
  String get sayImAngry;

  /// No description provided for @sayImTired.
  ///
  /// In tr, this message translates to:
  /// **'Yoruldum'**
  String get sayImTired;

  /// No description provided for @sayTooLoud.
  ///
  /// In tr, this message translates to:
  /// **'Ses çok fazla'**
  String get sayTooLoud;

  /// No description provided for @sayWantToPlay.
  ///
  /// In tr, this message translates to:
  /// **'Oynamak istiyorum'**
  String get sayWantToPlay;

  /// No description provided for @sayWantHug.
  ///
  /// In tr, this message translates to:
  /// **'Sarılmak istiyorum'**
  String get sayWantHug;

  /// No description provided for @breathStart.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte nefes alalım. Rahatça otur.'**
  String get breathStart;

  /// No description provided for @breathIn1.
  ///
  /// In tr, this message translates to:
  /// **'Burnundan yavaşça nefes al.'**
  String get breathIn1;

  /// No description provided for @breathOut1.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi ağzından yavaşça ver.'**
  String get breathOut1;

  /// No description provided for @breathIn2.
  ///
  /// In tr, this message translates to:
  /// **'Yine burnundan yavaşça al.'**
  String get breathIn2;

  /// No description provided for @breathOut2.
  ///
  /// In tr, this message translates to:
  /// **'Ve yavaşça ver.'**
  String get breathOut2;

  /// No description provided for @breathIn3.
  ///
  /// In tr, this message translates to:
  /// **'Bir kez daha, yavaşça al.'**
  String get breathIn3;

  /// No description provided for @breathOut3.
  ///
  /// In tr, this message translates to:
  /// **'Ve bırak.'**
  String get breathOut3;

  /// No description provided for @breathEnd.
  ///
  /// In tr, this message translates to:
  /// **'Çok güzel yaptın. Şimdi biraz daha sakinsin.'**
  String get breathEnd;

  /// No description provided for @breakTimeUp.
  ///
  /// In tr, this message translates to:
  /// **'Bugünlük ekran süresi bitti.\nYarın yine görüşürüz!'**
  String get breakTimeUp;

  /// No description provided for @breakRest.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi dinlenme zamanı.'**
  String get breakRest;

  /// No description provided for @breakTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mola zamanı'**
  String get breakTitle;

  /// No description provided for @familyComingSpoken.
  ///
  /// In tr, this message translates to:
  /// **'Ailen geliyor! Haberini gördüler ve yanına geliyorlar.'**
  String get familyComingSpoken;

  /// No description provided for @bannerComingTalk.
  ///
  /// In tr, this message translates to:
  /// **'Ailen geliyor · Konuşmak için dokun'**
  String get bannerComingTalk;

  /// No description provided for @bannerWalkieTalk.
  ///
  /// In tr, this message translates to:
  /// **'Ailen telsizde · Konuşmak için dokun'**
  String get bannerWalkieTalk;

  /// No description provided for @familyComing.
  ///
  /// In tr, this message translates to:
  /// **'Ailen geliyor'**
  String get familyComing;

  /// No description provided for @hello.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba'**
  String get hello;

  /// No description provided for @childStars.
  ///
  /// In tr, this message translates to:
  /// **'⭐ {stars} yıldızın var'**
  String childStars(int stars);

  /// No description provided for @moodQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Bugün nasıl hissediyorsun?'**
  String get moodQuestion;

  /// No description provided for @moodShared.
  ///
  /// In tr, this message translates to:
  /// **'Ailen nasıl hissettiğini görebilir.'**
  String get moodShared;

  /// No description provided for @walkieChildWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Ailen gelince konuşabilirsin'**
  String get walkieChildWaiting;

  /// No description provided for @walkieChildPeer.
  ///
  /// In tr, this message translates to:
  /// **'Ailen konuşuyor, dinle'**
  String get walkieChildPeer;

  /// No description provided for @walkieChildHeard.
  ///
  /// In tr, this message translates to:
  /// **'Seni duyuyorlar'**
  String get walkieChildHeard;

  /// No description provided for @walkieOpening.
  ///
  /// In tr, this message translates to:
  /// **'Telsiz açılıyor'**
  String get walkieOpening;

  /// No description provided for @connecting.
  ///
  /// In tr, this message translates to:
  /// **'Bağlanıyor'**
  String get connecting;

  /// No description provided for @walkieChildUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Şu an konuşulamıyor'**
  String get walkieChildUnavailable;

  /// No description provided for @walkieChildNoMic.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon kapalı. Ailenden yardım iste.'**
  String get walkieChildNoMic;

  /// No description provided for @walkieFamilyHears.
  ///
  /// In tr, this message translates to:
  /// **'Ailen seni duyuyor'**
  String get walkieFamilyHears;

  /// No description provided for @walkieReleaseHint.
  ///
  /// In tr, this message translates to:
  /// **'Bitince düğmeyi bırak.'**
  String get walkieReleaseHint;

  /// No description provided for @walkieFamilyTalks.
  ///
  /// In tr, this message translates to:
  /// **'Ailen konuşuyor'**
  String get walkieFamilyTalks;

  /// No description provided for @walkieListenHint.
  ///
  /// In tr, this message translates to:
  /// **'Sessizce dinle.'**
  String get walkieListenHint;

  /// No description provided for @walkieFamilyHere.
  ///
  /// In tr, this message translates to:
  /// **'Ailen burada!'**
  String get walkieFamilyHere;

  /// No description provided for @walkieHoldHint.
  ///
  /// In tr, this message translates to:
  /// **'Düğmeye basılı tut, konuş, sonra bırak.'**
  String get walkieHoldHint;

  /// No description provided for @walkieFamilySoon.
  ///
  /// In tr, this message translates to:
  /// **'Ailen birazdan gelir'**
  String get walkieFamilySoon;

  /// No description provided for @walkieFamilySoonHint.
  ///
  /// In tr, this message translates to:
  /// **'Ailen telsizi açınca burada konuşabilirsiniz.'**
  String get walkieFamilySoonHint;

  /// No description provided for @walkieNotWorking.
  ///
  /// In tr, this message translates to:
  /// **'Telsiz şu an çalışmıyor'**
  String get walkieNotWorking;

  /// No description provided for @askFamily.
  ///
  /// In tr, this message translates to:
  /// **'Ailenden yardım isteyebilirsin.'**
  String get askFamily;

  /// No description provided for @waitABit.
  ///
  /// In tr, this message translates to:
  /// **'Biraz bekle.'**
  String get waitABit;

  /// No description provided for @sectionClosedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Bu bölüm şu an kapalı'**
  String get sectionClosedTitle;

  /// No description provided for @sectionClosedHint.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfada başka bir şey seçebilirsin.'**
  String get sectionClosedHint;

  /// No description provided for @homePage.
  ///
  /// In tr, this message translates to:
  /// **'Ana sayfa'**
  String get homePage;

  /// No description provided for @cardsTouch.
  ///
  /// In tr, this message translates to:
  /// **'Kartlara dokun'**
  String get cardsTouch;

  /// No description provided for @cardsSay.
  ///
  /// In tr, this message translates to:
  /// **'Söyle'**
  String get cardsSay;

  /// No description provided for @cardsClear.
  ///
  /// In tr, this message translates to:
  /// **'Temizle'**
  String get cardsClear;

  /// No description provided for @companionAskAgain.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi nasıl hissediyorsun? Bana söyleyebilir ya da bir resim seçebilirsin.'**
  String get companionAskAgain;

  /// No description provided for @companionListening.
  ///
  /// In tr, this message translates to:
  /// **'Seni dinliyorum…'**
  String get companionListening;

  /// No description provided for @companionPictures.
  ///
  /// In tr, this message translates to:
  /// **'Resimlerden birini seçerek konuşabilirsin.'**
  String get companionPictures;

  /// No description provided for @companionStopListening.
  ///
  /// In tr, this message translates to:
  /// **'Dinlemeyi bitir'**
  String get companionStopListening;

  /// No description provided for @companionTapToStop.
  ///
  /// In tr, this message translates to:
  /// **'Bitirmek için dokun'**
  String get companionTapToStop;

  /// No description provided for @gameTryAgain.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar deneyelim'**
  String get gameTryAgain;

  /// No description provided for @gameGreat.
  ///
  /// In tr, this message translates to:
  /// **'Harika!'**
  String get gameGreat;

  /// No description provided for @gameGreatStar.
  ///
  /// In tr, this message translates to:
  /// **'Harika! 🌟'**
  String get gameGreatStar;

  /// No description provided for @gameRound.
  ///
  /// In tr, this message translates to:
  /// **'{total} turdan {current}.'**
  String gameRound(Object total, Object current);

  /// No description provided for @gameDoneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Harika oynadın!'**
  String get gameDoneTitle;

  /// No description provided for @gameStarsWon.
  ///
  /// In tr, this message translates to:
  /// **'⭐ × {stars} yıldız kazandın'**
  String gameStarsWon(int stars);

  /// No description provided for @gameTriedWell.
  ///
  /// In tr, this message translates to:
  /// **'Çok güzel denedin.'**
  String get gameTriedWell;

  /// No description provided for @gamePlayAgain.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar oyna'**
  String get gamePlayAgain;

  /// No description provided for @gameOther.
  ///
  /// In tr, this message translates to:
  /// **'Başka oyun'**
  String get gameOther;

  /// No description provided for @memorySpoken.
  ///
  /// In tr, this message translates to:
  /// **'Kartlara dokun ve eşlerini bul.'**
  String get memorySpoken;

  /// No description provided for @memoryFoundStar.
  ///
  /// In tr, this message translates to:
  /// **'Eşini buldun! 🌟'**
  String get memoryFoundStar;

  /// No description provided for @memoryAll.
  ///
  /// In tr, this message translates to:
  /// **'Harika! Hepsini buldun.'**
  String get memoryAll;

  /// No description provided for @memoryFound.
  ///
  /// In tr, this message translates to:
  /// **'Eşini buldun!'**
  String get memoryFound;

  /// No description provided for @memoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Eş kartları bul'**
  String get memoryTitle;

  /// No description provided for @memoryHidden.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı kart'**
  String get memoryHidden;

  /// No description provided for @sequenceSpoken.
  ///
  /// In tr, this message translates to:
  /// **'{title}. Önce ne yapıyoruz?'**
  String sequenceSpoken(Object title);

  /// No description provided for @sequenceDone.
  ///
  /// In tr, this message translates to:
  /// **'{step}. Harika! Doğru sırayla yaptın.'**
  String sequenceDone(Object step);

  /// No description provided for @helpSending.
  ///
  /// In tr, this message translates to:
  /// **'Ailene haber veriyorum…'**
  String get helpSending;

  /// No description provided for @helpUnsent.
  ///
  /// In tr, this message translates to:
  /// **'Ailene henüz ulaşamadım.'**
  String get helpUnsent;

  /// No description provided for @helpUnsentAdult.
  ///
  /// In tr, this message translates to:
  /// **'Yanında bir büyük varsa ondan yardım iste. Haberin hazır, birazdan kendiliğinden gidecek.'**
  String get helpUnsentAdult;

  /// No description provided for @helpUnsentCall.
  ///
  /// In tr, this message translates to:
  /// **'Aileni arayabilirsin. Haberin hazır, birazdan kendiliğinden gidecek.'**
  String get helpUnsentCall;

  /// No description provided for @helpSent.
  ///
  /// In tr, this message translates to:
  /// **'Ailene haber verdim.'**
  String get helpSent;

  /// No description provided for @helpSentHint.
  ///
  /// In tr, this message translates to:
  /// **'Sakin ol, güvendesin. Birazdan seninle olacaklar. Beklerken yavaşça nefes alabilirsin.'**
  String get helpSentHint;

  /// No description provided for @helpUnseen.
  ///
  /// In tr, this message translates to:
  /// **'Ailen haberi henüz görmedi.'**
  String get helpUnseen;

  /// No description provided for @helpUnseenAdult.
  ///
  /// In tr, this message translates to:
  /// **'Haberin onları bekliyor. Yanında bir büyük varsa ondan yardım iste.'**
  String get helpUnseenAdult;

  /// No description provided for @helpUnseenCall.
  ///
  /// In tr, this message translates to:
  /// **'Haberin onları bekliyor. İstersen aileni ara.'**
  String get helpUnseenCall;

  /// No description provided for @helpComing.
  ///
  /// In tr, this message translates to:
  /// **'Ailen geliyor! 💛'**
  String get helpComing;

  /// No description provided for @helpComingHint.
  ///
  /// In tr, this message translates to:
  /// **'Haberini gördüler ve yanına geliyorlar.'**
  String get helpComingHint;

  /// No description provided for @back.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get back;

  /// No description provided for @helpCannotCall.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihaz arama yapamıyor. Numarayı bir büyüğe göster:\n{phone}'**
  String helpCannotCall(Object phone);

  /// No description provided for @talkToFamily.
  ///
  /// In tr, this message translates to:
  /// **'Ailemle konuş'**
  String get talkToFamily;

  /// No description provided for @homeScreen.
  ///
  /// In tr, this message translates to:
  /// **'Ana ekran'**
  String get homeScreen;

  /// No description provided for @callFamily.
  ///
  /// In tr, this message translates to:
  /// **'Aileni ara'**
  String get callFamily;

  /// No description provided for @breatheTogether.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte nefes alalım'**
  String get breatheTogether;

  /// No description provided for @helpByMistake.
  ///
  /// In tr, this message translates to:
  /// **'Yanlışlıkla bastım'**
  String get helpByMistake;

  /// No description provided for @locationDenied.
  ///
  /// In tr, this message translates to:
  /// **'Konum izni kapalı'**
  String get locationDenied;

  /// No description provided for @locationSetupDenied.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğunuzun yerini görebilmeniz için iPhone Ayarları\'nda Autism Support → Konum bölümünden \"Uygulamayı Kullanırken\"i seçin ve \"Kesin Konum\"u açın.'**
  String get locationSetupDenied;

  /// No description provided for @locationServicesOff.
  ///
  /// In tr, this message translates to:
  /// **'Konum Servisleri kapalı'**
  String get locationServicesOff;

  /// No description provided for @locationSetupServices.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefonda konum tamamen kapalı. Ayarlar → Gizlilik ve Güvenlik → Konum Servisleri\'ni açın.'**
  String get locationSetupServices;

  /// No description provided for @forParent.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn için'**
  String get forParent;

  /// No description provided for @locationSetupAsk.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğunuzun yerini yalnızca siz görürsünüz. iPhone sorduğunda \"Uygulamayı Kullanırken İzin Ver\"i seçin; \"Kesin Konum\" açık kalsın.'**
  String get locationSetupAsk;

  /// No description provided for @locationAllow.
  ///
  /// In tr, this message translates to:
  /// **'İzinleri ver'**
  String get locationAllow;

  /// No description provided for @locationSharing.
  ///
  /// In tr, this message translates to:
  /// **'Konum paylaşımı'**
  String get locationSharing;

  /// No description provided for @notNow.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi değil'**
  String get notNow;

  /// No description provided for @exitPinHint.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk modundan çıkarken bu PIN sorulur. Çocuğunuza söylemeyin.'**
  String get exitPinHint;

  /// No description provided for @exitPinTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış PIN\'i belirleyin'**
  String get exitPinTitle;

  /// No description provided for @videoMissing.
  ///
  /// In tr, this message translates to:
  /// **'Video bulunamadı'**
  String get videoMissing;

  /// No description provided for @videoAgain.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar izle'**
  String get videoAgain;

  /// No description provided for @videoPause.
  ///
  /// In tr, this message translates to:
  /// **'Durdur'**
  String get videoPause;

  /// No description provided for @videoPlay.
  ///
  /// In tr, this message translates to:
  /// **'Oynat'**
  String get videoPlay;

  /// No description provided for @videoRestart.
  ///
  /// In tr, this message translates to:
  /// **'Baştan başlat'**
  String get videoRestart;

  /// No description provided for @scheduleStepSpoken.
  ///
  /// In tr, this message translates to:
  /// **'Aferin! {step} bitti.'**
  String scheduleStepSpoken(Object step);

  /// No description provided for @scheduleAllDone.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü adımların bitti.'**
  String get scheduleAllDone;

  /// No description provided for @scheduleNow.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi'**
  String get scheduleNow;

  /// No description provided for @scheduleDone.
  ///
  /// In tr, this message translates to:
  /// **'Bitti'**
  String get scheduleDone;

  /// No description provided for @scheduleNext.
  ///
  /// In tr, this message translates to:
  /// **'Sonra'**
  String get scheduleNext;

  /// No description provided for @hintCompanion.
  ///
  /// In tr, this message translates to:
  /// **'Bulut ile sohbet et'**
  String get hintCompanion;

  /// No description provided for @hintGames.
  ///
  /// In tr, this message translates to:
  /// **'Eğitici oyunlar'**
  String get hintGames;

  /// No description provided for @hintVideos.
  ///
  /// In tr, this message translates to:
  /// **'İzle ve öğren'**
  String get hintVideos;

  /// No description provided for @hintSchedule.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü adımlar'**
  String get hintSchedule;

  /// No description provided for @hintCards.
  ///
  /// In tr, this message translates to:
  /// **'Ne istediğini göster'**
  String get hintCards;

  /// No description provided for @hintWalkie.
  ///
  /// In tr, this message translates to:
  /// **'Ailenle konuş'**
  String get hintWalkie;

  /// No description provided for @hintCalm.
  ///
  /// In tr, this message translates to:
  /// **'Yavaşça nefes al'**
  String get hintCalm;

  /// No description provided for @help.
  ///
  /// In tr, this message translates to:
  /// **'Yardım'**
  String get help;

  /// No description provided for @switchToParent.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn moduna geç'**
  String get switchToParent;

  /// No description provided for @pairingWrongCode.
  ///
  /// In tr, this message translates to:
  /// **'Kod yanlış veya süresi dolmuş. Ebeveyn telefonundan yeni kod alın.'**
  String get pairingWrongCode;

  /// No description provided for @connectionFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kurulamadı. İnterneti kontrol edip tekrar deneyin.'**
  String get connectionFailed;

  /// No description provided for @pairingRejected.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı onaylanmadı. Yeni kodla tekrar deneyebilirsiniz.'**
  String get pairingRejected;

  /// No description provided for @pairingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Cihazı Eşleştir'**
  String get pairingTitle;

  /// No description provided for @pairingIntro.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn telefonunun ana sayfasında \"Cihaz eşleştir\"e dokunun ve çıkan {length} haneli kodu buraya girin.'**
  String pairingIntro(Object length);

  /// No description provided for @pairingButton.
  ///
  /// In tr, this message translates to:
  /// **'Eşleştir'**
  String get pairingButton;

  /// No description provided for @pairingDemoCode.
  ///
  /// In tr, this message translates to:
  /// **'Demo kodu: {code}'**
  String pairingDemoCode(Object code);

  /// No description provided for @pairingWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Onay bekleniyor'**
  String get pairingWaiting;

  /// No description provided for @pairingCompare.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn telefonunda da bu sayı çıkacak. Aynıysa oradan onaylayın.'**
  String get pairingCompare;

  /// No description provided for @nameMissing.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen adınızı yazın.'**
  String get nameMissing;

  /// No description provided for @registerTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt Ol'**
  String get registerTitle;

  /// No description provided for @fullName.
  ///
  /// In tr, this message translates to:
  /// **'Ad Soyad'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get email;

  /// No description provided for @registerConsent.
  ///
  /// In tr, this message translates to:
  /// **'Aydınlatma metnini okudum; çocuğumun verilerinin ve konumunun işlenmesine onay veriyorum.'**
  String get registerConsent;

  /// No description provided for @createAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap oluştur'**
  String get createAccount;

  /// No description provided for @confirmAccount.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn hesabınızı doğrulayın'**
  String get confirmAccount;

  /// No description provided for @accountPassword.
  ///
  /// In tr, this message translates to:
  /// **'Hesap şifresi'**
  String get accountPassword;

  /// No description provided for @confirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get confirm;

  /// No description provided for @bulut.
  ///
  /// In tr, this message translates to:
  /// **'Bulut'**
  String get bulut;

  /// No description provided for @codeInputLabel.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama kodu, {length} hane'**
  String codeInputLabel(Object length);

  /// No description provided for @talkButtonLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bas-konuş düğmesi'**
  String get talkButtonLabel;

  /// No description provided for @parentPin.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn PIN\'i'**
  String get parentPin;

  /// No description provided for @pinWait.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla yanlış deneme. Yeniden deneme saati: {time}'**
  String pinWait(Object time);

  /// No description provided for @pinWrong.
  ///
  /// In tr, this message translates to:
  /// **'PIN yanlış, tekrar deneyin.'**
  String get pinWrong;

  /// No description provided for @pinForgot.
  ///
  /// In tr, this message translates to:
  /// **'PIN\'imi unuttum'**
  String get pinForgot;

  /// No description provided for @pinsDiffer.
  ///
  /// In tr, this message translates to:
  /// **'İki PIN aynı değil, baştan girin.'**
  String get pinsDiffer;

  /// No description provided for @pinRepeat.
  ///
  /// In tr, this message translates to:
  /// **'PIN\'inizi bir kez daha girin'**
  String get pinRepeat;

  /// No description provided for @micNeeded.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon izni gerekiyor (Ayarlar → Autism Support).'**
  String get micNeeded;

  /// No description provided for @holdToTalkHint.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmak için düğmeyi basılı tut.'**
  String get holdToTalkHint;

  /// No description provided for @recording.
  ///
  /// In tr, this message translates to:
  /// **'Dinliyorum… {time}'**
  String recording(Object time);

  /// No description provided for @sending.
  ///
  /// In tr, this message translates to:
  /// **'Gönderiliyor…'**
  String get sending;

  /// No description provided for @quickActions.
  ///
  /// In tr, this message translates to:
  /// **'Hızlı işlemler'**
  String get quickActions;

  /// No description provided for @today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get today;

  /// No description provided for @goodMorning.
  ///
  /// In tr, this message translates to:
  /// **'Günaydın'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In tr, this message translates to:
  /// **'İyi günler'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In tr, this message translates to:
  /// **'İyi akşamlar'**
  String get goodEvening;

  /// No description provided for @firstChildTitle.
  ///
  /// In tr, this message translates to:
  /// **'İlk çocuk profilini ekleyin'**
  String get firstChildTitle;

  /// No description provided for @firstChildHint.
  ///
  /// In tr, this message translates to:
  /// **'Profil oluşturunca çocuğunuzun cihazını eşleştirebilir ya da bu telefonu çocuk moduna alabilirsiniz.'**
  String get firstChildHint;

  /// No description provided for @add.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// No description provided for @childSummary.
  ///
  /// In tr, this message translates to:
  /// **'{age} yaş · ⭐ {stars} yıldız'**
  String childSummary(Object age, int stars);

  /// No description provided for @rightNow.
  ///
  /// In tr, this message translates to:
  /// **'ŞU AN'**
  String get rightNow;

  /// No description provided for @switchToChild.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk moduna geç'**
  String get switchToChild;

  /// No description provided for @switchToChildHint.
  ///
  /// In tr, this message translates to:
  /// **'Telefonu çocuğunuza verin. Geri dönmek için Face ID veya PIN gerekir.'**
  String get switchToChildHint;

  /// No description provided for @location.
  ///
  /// In tr, this message translates to:
  /// **'Konum'**
  String get location;

  /// No description provided for @locationTileHint.
  ///
  /// In tr, this message translates to:
  /// **'Son görülen yer'**
  String get locationTileHint;

  /// No description provided for @walkie.
  ///
  /// In tr, this message translates to:
  /// **'Telsiz'**
  String get walkie;

  /// No description provided for @walkieTileHint.
  ///
  /// In tr, this message translates to:
  /// **'Canlı konuş'**
  String get walkieTileHint;

  /// No description provided for @dailySchedule.
  ///
  /// In tr, this message translates to:
  /// **'Günlük program'**
  String get dailySchedule;

  /// No description provided for @scheduleTileHint.
  ///
  /// In tr, this message translates to:
  /// **'Resimli adımlar'**
  String get scheduleTileHint;

  /// No description provided for @restrictions.
  ///
  /// In tr, this message translates to:
  /// **'Kısıtlamalar'**
  String get restrictions;

  /// No description provided for @restrictionsTileHint.
  ///
  /// In tr, this message translates to:
  /// **'Süre ve içerik'**
  String get restrictionsTileHint;

  /// No description provided for @reports.
  ///
  /// In tr, this message translates to:
  /// **'Raporlar'**
  String get reports;

  /// No description provided for @lastSevenDays.
  ///
  /// In tr, this message translates to:
  /// **'Son 7 gün'**
  String get lastSevenDays;

  /// No description provided for @pairDevice.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz eşleştir'**
  String get pairDevice;

  /// No description provided for @connectPhone.
  ///
  /// In tr, this message translates to:
  /// **'Telefon bağla'**
  String get connectPhone;

  /// No description provided for @phonesConnected.
  ///
  /// In tr, this message translates to:
  /// **'{phones} telefon bağlı'**
  String phonesConnected(int phones);

  /// No description provided for @noMoodYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz duygu seçilmedi'**
  String get noMoodYet;

  /// No description provided for @lastMood.
  ///
  /// In tr, this message translates to:
  /// **'Son duygu: {mood}'**
  String lastMood(Object mood);

  /// No description provided for @noMoodHint.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğunuz \"Konuşalım\"da modunu seçince burada görünür.'**
  String get noMoodHint;

  /// No description provided for @correctOf.
  ///
  /// In tr, this message translates to:
  /// **'{correct}/{total} doğru'**
  String correctOf(Object correct, Object total);

  /// No description provided for @seeFullReport.
  ///
  /// In tr, this message translates to:
  /// **'Tüm raporu gör'**
  String get seeFullReport;

  /// No description provided for @locationUpdates.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk modu açıkken konum birkaç dakikada bir güncellenir.'**
  String get locationUpdates;

  /// No description provided for @addChildFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce bir çocuk ekleyin.'**
  String get addChildFirst;

  /// No description provided for @sharingUnknown.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmiyor'**
  String get sharingUnknown;

  /// No description provided for @sharingUnknownHint.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğun cihazında uygulama açılınca izin durumu burada görünür.'**
  String get sharingUnknownHint;

  /// No description provided for @sharingThisPhone.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefon'**
  String get sharingThisPhone;

  /// No description provided for @sharingThisPhoneHint.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk modu sizin telefonunuzda açılıyor; gösterilen yer bu telefonun konumu.'**
  String get sharingThisPhoneHint;

  /// No description provided for @sharingApproximate.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşık konum'**
  String get sharingApproximate;

  /// No description provided for @sharingApproximateHint.
  ///
  /// In tr, this message translates to:
  /// **'Konum kilometreler düzeyinde. Çocuğun cihazında Ayarlar → Autism Support → Konum → \"Kesin Konum\"u açın.'**
  String get sharingApproximateHint;

  /// No description provided for @sharingPrecise.
  ///
  /// In tr, this message translates to:
  /// **'Açık · Kesin'**
  String get sharingPrecise;

  /// No description provided for @sharingPreciseHint.
  ///
  /// In tr, this message translates to:
  /// **'Çocuk modu açıkken, ekran kilitlense de gelir. Çocuk uygulamayı kaydırıp tamamen kapatırsa durur.'**
  String get sharingPreciseHint;

  /// No description provided for @sharingNotAsked.
  ///
  /// In tr, this message translates to:
  /// **'İzin henüz verilmedi'**
  String get sharingNotAsked;

  /// No description provided for @sharingNotAskedHint.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğun cihazında uygulamayı açın ve \"Konum paylaşımı\" ekranında \"İzinleri ver\"e dokunun.'**
  String get sharingNotAskedHint;

  /// No description provided for @sharingDeniedHint.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğun cihazında Ayarlar → Autism Support → Konum → \"Uygulamayı Kullanırken\"i seçin.'**
  String get sharingDeniedHint;

  /// No description provided for @sharingServicesHint.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğun cihazında Ayarlar → Gizlilik ve Güvenlik → Konum Servisleri\'ni açın.'**
  String get sharingServicesHint;

  /// No description provided for @unlockReason.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn alanını açmak için kimliğinizi doğrulayın'**
  String get unlockReason;

  /// No description provided for @unlockFaceId.
  ///
  /// In tr, this message translates to:
  /// **'Face ID ile aç'**
  String get unlockFaceId;

  /// No description provided for @unlockPin.
  ///
  /// In tr, this message translates to:
  /// **'PIN ile gir'**
  String get unlockPin;

  /// No description provided for @unlockTryFaceId.
  ///
  /// In tr, this message translates to:
  /// **'Face ID ile dene'**
  String get unlockTryFaceId;

  /// No description provided for @parentArea.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn alanı'**
  String get parentArea;

  /// No description provided for @unlockHint.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için kimliğinizi doğrulayın'**
  String get unlockHint;

  /// No description provided for @unlockHintFor.
  ///
  /// In tr, this message translates to:
  /// **'{email} · Devam etmek için kimliğinizi doğrulayın'**
  String unlockHintFor(Object email);

  /// No description provided for @tabHome.
  ///
  /// In tr, this message translates to:
  /// **'Ana Sayfa'**
  String get tabHome;

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @walkieParentWaiting.
  ///
  /// In tr, this message translates to:
  /// **'{name} telsizi açınca konuşabilirsiniz'**
  String walkieParentWaiting(Object name);

  /// No description provided for @walkiePeerTalkingNow.
  ///
  /// In tr, this message translates to:
  /// **'{name} konuşuyor…'**
  String walkiePeerTalkingNow(Object name);

  /// No description provided for @walkieParentTalking.
  ///
  /// In tr, this message translates to:
  /// **'Konuşuyorsunuz… bırakınca biter'**
  String get walkieParentTalking;

  /// No description provided for @walkieParentNoMic.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon izni yok · yalnızca dinleyebilirsiniz (Ayarlar → Autism Support → Mikrofon)'**
  String get walkieParentNoMic;

  /// No description provided for @walkieDemo.
  ///
  /// In tr, this message translates to:
  /// **'Demo modu: canlı ses için iki telefon ve Firebase bağlantısı gerekir.'**
  String get walkieDemo;

  /// No description provided for @walkieHearsYou.
  ///
  /// In tr, this message translates to:
  /// **'Sizi duyuyor'**
  String get walkieHearsYou;

  /// No description provided for @walkieHearsYouHint.
  ///
  /// In tr, this message translates to:
  /// **'Sesiniz {name}\'in telefonundan anında çıkıyor.'**
  String walkieHearsYouHint(Object name);

  /// No description provided for @walkiePeerTalks.
  ///
  /// In tr, this message translates to:
  /// **'{name} konuşuyor'**
  String walkiePeerTalks(Object name);

  /// No description provided for @walkiePeerTalksHint.
  ///
  /// In tr, this message translates to:
  /// **'Dinleyin; bitince siz konuşabilirsiniz.'**
  String get walkiePeerTalksHint;

  /// No description provided for @connectingNow.
  ///
  /// In tr, this message translates to:
  /// **'Bağlanıyor…'**
  String get connectingNow;

  /// No description provided for @walkieConnectingHint.
  ///
  /// In tr, this message translates to:
  /// **'Ses bağlantısı kuruluyor.'**
  String get walkieConnectingHint;

  /// No description provided for @walkieNotYet.
  ///
  /// In tr, this message translates to:
  /// **'{name} henüz telsizde değil'**
  String walkieNotYet(Object name);

  /// No description provided for @walkieNotYetHint.
  ///
  /// In tr, this message translates to:
  /// **'{name}\'in ekranında \"Ailen telsizde\" yazısı çıktı. Telsizi açınca ikiniz de anında konuşabilirsiniz.'**
  String walkieNotYetHint(Object name);

  /// No description provided for @walkieChannelOpen.
  ///
  /// In tr, this message translates to:
  /// **'Kanal açık'**
  String get walkieChannelOpen;

  /// No description provided for @walkieChannelHint.
  ///
  /// In tr, this message translates to:
  /// **'Düğmeye basılı tutup konuşun; {name} sizi anında duyar. Bırakınca {name} cevap verebilir.'**
  String walkieChannelHint(Object name);

  /// No description provided for @walkieFailed.
  ///
  /// In tr, this message translates to:
  /// **'Ses bağlantısı kurulamadı'**
  String get walkieFailed;

  /// No description provided for @walkieFailedHint.
  ///
  /// In tr, this message translates to:
  /// **'İki telefonun da internete bağlı olduğunu kontrol edin. Telsiz denemeyi sürdürüyor.'**
  String get walkieFailedHint;

  /// No description provided for @statusConnected.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı'**
  String get statusConnected;

  /// No description provided for @statusWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Bekleniyor'**
  String get statusWaiting;

  /// No description provided for @statusFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bağlanamadı'**
  String get statusFailed;

  /// No description provided for @reportsOf.
  ///
  /// In tr, this message translates to:
  /// **'{name} · Raporlar'**
  String reportsOf(Object name);

  /// No description provided for @reportsEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Son 7 günde kayıt yok'**
  String get reportsEmpty;

  /// No description provided for @reportsEmptyHint.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğunuz uygulamayı kullandıkça süreler, oyun sonuçları ve duygular burada görünür.'**
  String get reportsEmptyHint;

  /// No description provided for @reportTotal.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get reportTotal;

  /// No description provided for @reportDailyAverage.
  ///
  /// In tr, this message translates to:
  /// **'Günlük ort.'**
  String get reportDailyAverage;

  /// No description provided for @reportGameCorrect.
  ///
  /// In tr, this message translates to:
  /// **'Oyunda doğru'**
  String get reportGameCorrect;

  /// No description provided for @reportDailyUse.
  ///
  /// In tr, this message translates to:
  /// **'Günlük kullanım'**
  String get reportDailyUse;

  /// No description provided for @reportBySection.
  ///
  /// In tr, this message translates to:
  /// **'Bölümlere göre'**
  String get reportBySection;

  /// No description provided for @reportNoSections.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta bölüm kullanımı yok.'**
  String get reportNoSections;

  /// No description provided for @reportMoods.
  ///
  /// In tr, this message translates to:
  /// **'Duygu günlüğü'**
  String get reportMoods;

  /// No description provided for @reportNoMoods.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta duygu seçilmedi. Çocuğunuz ana ekranda \"Bugün nasıl hissediyorsun?\" sorusuna cevap verince burada görünür.'**
  String get reportNoMoods;

  /// No description provided for @reportSessions.
  ///
  /// In tr, this message translates to:
  /// **'{sessions} oturum · {time}'**
  String reportSessions(int sessions, Object time);

  /// No description provided for @reportRate.
  ///
  /// In tr, this message translates to:
  /// **'%{percent} doğru'**
  String reportRate(Object percent);

  /// No description provided for @screenTime.
  ///
  /// In tr, this message translates to:
  /// **'Ekran süresi'**
  String get screenTime;

  /// No description provided for @dailyLimit.
  ///
  /// In tr, this message translates to:
  /// **'Günlük süre sınırı'**
  String get dailyLimit;

  /// No description provided for @dailyLimitHint.
  ///
  /// In tr, this message translates to:
  /// **'Oyunlar, Videolar ve Konuşalım sayılır'**
  String get dailyLimitHint;

  /// No description provided for @dailyLimitValue.
  ///
  /// In tr, this message translates to:
  /// **'Günde {minutes} dakika'**
  String dailyLimitValue(Object minutes);

  /// No description provided for @minutesShort.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk'**
  String minutesShort(Object minutes);

  /// No description provided for @allowedHours.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım saatleri: {from}:00 – {to}:00'**
  String allowedHours(Object from, Object to);

  /// No description provided for @difficulty.
  ///
  /// In tr, this message translates to:
  /// **'Oyun zorluğu'**
  String get difficulty;

  /// No description provided for @difficultyEasy.
  ///
  /// In tr, this message translates to:
  /// **'Kolay'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In tr, this message translates to:
  /// **'Zor'**
  String get difficultyHard;

  /// No description provided for @sensorySettings.
  ///
  /// In tr, this message translates to:
  /// **'Duyusal ayarlar'**
  String get sensorySettings;

  /// No description provided for @sounds.
  ///
  /// In tr, this message translates to:
  /// **'Sesler'**
  String get sounds;

  /// No description provided for @soundsHint.
  ///
  /// In tr, this message translates to:
  /// **'Bulut, yönergeler ve videolar. Kapalıyken de Kartlar konuşur: çocuğunuzun kendi sözüdür.'**
  String get soundsHint;

  /// No description provided for @animations.
  ///
  /// In tr, this message translates to:
  /// **'Animasyonlar'**
  String get animations;

  /// No description provided for @animationsHint.
  ///
  /// In tr, this message translates to:
  /// **'Kapalıyken ekranlar tamamen durağan olur'**
  String get animationsHint;

  /// No description provided for @scheduleReset.
  ///
  /// In tr, this message translates to:
  /// **'Yeni gün: tüm adımları sıfırla'**
  String get scheduleReset;

  /// No description provided for @scheduleAddStep.
  ///
  /// In tr, this message translates to:
  /// **'Adım ekle'**
  String get scheduleAddStep;

  /// No description provided for @scheduleEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Programda adım yok.'**
  String get scheduleEmpty;

  /// No description provided for @stepCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get stepCompleted;

  /// No description provided for @stepWaiting.
  ///
  /// In tr, this message translates to:
  /// **'Bekliyor'**
  String get stepWaiting;

  /// No description provided for @stepName.
  ///
  /// In tr, this message translates to:
  /// **'Adım (ör. Elini yıka)'**
  String get stepName;

  /// No description provided for @faceIdEnableReason.
  ///
  /// In tr, this message translates to:
  /// **'Face ID ile kilidi açmayı etkinleştirin'**
  String get faceIdEnableReason;

  /// No description provided for @faceIdFailed.
  ///
  /// In tr, this message translates to:
  /// **'Face ID doğrulanamadı. Cihaz ayarlarından Face ID\'yi kontrol edin.'**
  String get faceIdFailed;

  /// No description provided for @updateMyDetails.
  ///
  /// In tr, this message translates to:
  /// **'Bilgilerimi güncelle'**
  String get updateMyDetails;

  /// No description provided for @updateMyDetailsHint.
  ///
  /// In tr, this message translates to:
  /// **'Ad, e-posta, telefon ve şifre'**
  String get updateMyDetailsHint;

  /// No description provided for @security.
  ///
  /// In tr, this message translates to:
  /// **'Güvenlik'**
  String get security;

  /// No description provided for @faceIdLock.
  ///
  /// In tr, this message translates to:
  /// **'Face ID ile kilit'**
  String get faceIdLock;

  /// No description provided for @faceIdLockHint.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn alanına geçerken Face ID sorulur'**
  String get faceIdLockHint;

  /// No description provided for @changePin.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn PIN\'ini değiştir'**
  String get changePin;

  /// No description provided for @changePinHint.
  ///
  /// In tr, this message translates to:
  /// **'Face ID kullanılamadığında sorulur'**
  String get changePinHint;

  /// No description provided for @thisDevice.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihaz'**
  String get thisDevice;

  /// No description provided for @switchToChildFor.
  ///
  /// In tr, this message translates to:
  /// **'{name} için çocuk moduna geç'**
  String switchToChildFor(Object name);

  /// No description provided for @faceIdToReturn.
  ///
  /// In tr, this message translates to:
  /// **'Geri dönmek için Face ID gerekir'**
  String get faceIdToReturn;

  /// No description provided for @makeChildsPhone.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefonu çocuğumun telefonu yap'**
  String get makeChildsPhone;

  /// No description provided for @makeChildsPhoneHint.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir telefondan kodla eşleştirilir'**
  String get makeChildsPhoneHint;

  /// No description provided for @makeChildsPhoneAsk.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefon çocuğunuzun telefonu olsun mu?'**
  String get makeChildsPhoneAsk;

  /// No description provided for @makeChildsPhoneDetail.
  ///
  /// In tr, this message translates to:
  /// **'Ebeveyn alanından çıkılacak ve eşleştirme kodu istenecek. Kodu, ebeveyn hesabınızın açık olduğu başka bir telefondan alabilirsiniz.'**
  String get makeChildsPhoneDetail;

  /// No description provided for @change.
  ///
  /// In tr, this message translates to:
  /// **'Değiştir'**
  String get change;

  /// No description provided for @privacy.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik'**
  String get privacy;

  /// No description provided for @privacyDetail.
  ///
  /// In tr, this message translates to:
  /// **'Bulut ile yapılan sohbetler kaydedilmez; yalnızca seçilen duygu raporlarda görünür. Konum ve sesli mesajlar yalnızca sizin ve eşleşmiş cihazın erişebildiği şekilde saklanır.'**
  String get privacyDetail;

  /// No description provided for @signOutAsk.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yapmak istediğinize emin misiniz?'**
  String get signOutAsk;

  /// No description provided for @signOutDetail.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar girmek için e-posta ve şifreniz, ardından Face ID gerekecek.'**
  String get signOutDetail;

  /// No description provided for @newPin.
  ///
  /// In tr, this message translates to:
  /// **'Yeni PIN'**
  String get newPin;

  /// No description provided for @currentPin.
  ///
  /// In tr, this message translates to:
  /// **'Şimdiki PIN\'iniz'**
  String get currentPin;

  /// No description provided for @emailLinkSent.
  ///
  /// In tr, this message translates to:
  /// **'Yeni adrese onay bağlantısı gönderdik; onaylayınca e-postanız değişir.'**
  String get emailLinkSent;

  /// No description provided for @emailUpdated.
  ///
  /// In tr, this message translates to:
  /// **'E-postanız güncellendi.'**
  String get emailUpdated;

  /// No description provided for @changeEmail.
  ///
  /// In tr, this message translates to:
  /// **'E-postayı değiştir'**
  String get changeEmail;

  /// No description provided for @newEmail.
  ///
  /// In tr, this message translates to:
  /// **'Yeni e-posta'**
  String get newEmail;

  /// No description provided for @currentPassword.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut şifre'**
  String get currentPassword;

  /// No description provided for @phoneAdded.
  ///
  /// In tr, this message translates to:
  /// **'Telefon numaranız doğrulandı ve eklendi.'**
  String get phoneAdded;

  /// No description provided for @phoneNumber.
  ///
  /// In tr, this message translates to:
  /// **'Telefon numarası'**
  String get phoneNumber;

  /// No description provided for @enterSmsCode.
  ///
  /// In tr, this message translates to:
  /// **'SMS kodunu girin'**
  String get enterSmsCode;

  /// No description provided for @smsCodeSentTo.
  ///
  /// In tr, this message translates to:
  /// **'{phone} numarasına gönderilen 6 haneli kodu girin.'**
  String smsCodeSentTo(Object phone);

  /// No description provided for @verify.
  ///
  /// In tr, this message translates to:
  /// **'Doğrula'**
  String get verify;

  /// No description provided for @newPasswordsDiffer.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifreler aynı değil.'**
  String get newPasswordsDiffer;

  /// No description provided for @passwordChangedShort.
  ///
  /// In tr, this message translates to:
  /// **'Şifreniz değiştirildi.'**
  String get passwordChangedShort;

  /// No description provided for @nameUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Adınız güncellendi.'**
  String get nameUpdated;

  /// No description provided for @signInDetails.
  ///
  /// In tr, this message translates to:
  /// **'Giriş bilgileri'**
  String get signInDetails;

  /// No description provided for @phone.
  ///
  /// In tr, this message translates to:
  /// **'Telefon'**
  String get phone;

  /// No description provided for @phoneNotAdded.
  ///
  /// In tr, this message translates to:
  /// **'Eklenmedi · şifremi unuttum için ekleyin'**
  String get phoneNotAdded;

  /// No description provided for @phoneVerified.
  ///
  /// In tr, this message translates to:
  /// **'{phone} · doğrulandı'**
  String phoneVerified(Object phone);

  /// No description provided for @profileSecurityNote.
  ///
  /// In tr, this message translates to:
  /// **'E-posta ve şifre değişikliklerinde güvenliğiniz için mevcut şifreniz sorulur. Telefon numarası SMS koduyla doğrulanmadan eklenmez.'**
  String get profileSecurityNote;

  /// No description provided for @notPaired.
  ///
  /// In tr, this message translates to:
  /// **'Bağlanmadı'**
  String get notPaired;

  /// No description provided for @activeNow.
  ///
  /// In tr, this message translates to:
  /// **'Şu an aktif'**
  String get activeNow;

  /// No description provided for @noActivity.
  ///
  /// In tr, this message translates to:
  /// **'Bir etkinlikte değil'**
  String get noActivity;

  /// No description provided for @newPhoneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni telefon bağlanmak istiyor'**
  String get newPhoneTitle;

  /// No description provided for @newPhoneAsk.
  ///
  /// In tr, this message translates to:
  /// **'Bir telefon {name} profilinin kodunu girdi. O telefonun ekranında bu sayı yazıyor mu?'**
  String newPhoneAsk(Object name);

  /// No description provided for @newPhoneWarning.
  ///
  /// In tr, this message translates to:
  /// **'Kodu siz girmediyseniz reddedin.'**
  String get newPhoneWarning;

  /// No description provided for @newPhoneReject.
  ///
  /// In tr, this message translates to:
  /// **'Farklı, reddet'**
  String get newPhoneReject;

  /// No description provided for @newPhoneApprove.
  ///
  /// In tr, this message translates to:
  /// **'Aynı, onayla'**
  String get newPhoneApprove;

  /// No description provided for @asksForHelp.
  ///
  /// In tr, this message translates to:
  /// **'{name} yardım istiyor'**
  String asksForHelp(Object name);

  /// No description provided for @helpOnMyWay.
  ///
  /// In tr, this message translates to:
  /// **'Gördüm, geliyorum'**
  String get helpOnMyWay;

  /// No description provided for @talkByWalkie.
  ///
  /// In tr, this message translates to:
  /// **'Telsizle konuş'**
  String get talkByWalkie;

  /// No description provided for @onYourWay.
  ///
  /// In tr, this message translates to:
  /// **'{name} için yola çıktınız'**
  String onYourWay(Object name);

  /// No description provided for @closeCallHint.
  ///
  /// In tr, this message translates to:
  /// **'Yanına ulaşınca çağrıyı kapatın'**
  String get closeCallHint;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @helpPhoneAdd.
  ///
  /// In tr, this message translates to:
  /// **'Yardım numarası ekleyin'**
  String get helpPhoneAdd;

  /// No description provided for @helpPhoneAddHint.
  ///
  /// In tr, this message translates to:
  /// **'İnternet yokken Yardım\'a basılırsa çocuğunuz sizi arayabilsin.'**
  String get helpPhoneAddHint;

  /// No description provided for @helpPhoneOf.
  ///
  /// In tr, this message translates to:
  /// **'Yardım numarası · {name}'**
  String helpPhoneOf(Object name);

  /// No description provided for @helpPhoneMissing.
  ///
  /// In tr, this message translates to:
  /// **'Ekli değil. İnternet yokken sizi arayamaz.'**
  String get helpPhoneMissing;

  /// No description provided for @helpPhone.
  ///
  /// In tr, this message translates to:
  /// **'Yardım numarası'**
  String get helpPhone;

  /// No description provided for @helpPhoneDetail.
  ///
  /// In tr, this message translates to:
  /// **'{name} internet yokken Yardım\'a basarsa ekranında \"Aileni ara\" düğmesi çıkar ve bu numara aranır.'**
  String helpPhoneDetail(Object name);

  /// No description provided for @notifyAskTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yardım çağrısını kaçırmayın'**
  String get notifyAskTitle;

  /// No description provided for @notifyAskDetail.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğunuz Yardım\'a basınca telefonunuza bildirim gelsin. Bunun için bildirim izni gerekiyor.'**
  String get notifyAskDetail;

  /// No description provided for @allow.
  ///
  /// In tr, this message translates to:
  /// **'İzin ver'**
  String get allow;

  /// No description provided for @notifyOff.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler kapalı'**
  String get notifyOff;

  /// No description provided for @notifyOffHint.
  ///
  /// In tr, this message translates to:
  /// **'Yardım çağrısını ancak uygulama açıkken görürsünüz. Açmak için dokunun.'**
  String get notifyOffHint;

  /// No description provided for @codeFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kod alınamadı. İnternet bağlantınızı kontrol edin.'**
  String get codeFailed;

  /// No description provided for @removePhoneAsk.
  ///
  /// In tr, this message translates to:
  /// **'Telefon kaldırılsın mı?'**
  String get removePhoneAsk;

  /// No description provided for @removePhoneDetail.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefon {name} profilinden çıkar ve artık yardım çağrısı gönderemez. Yeniden bağlamak için yeni kod gerekir.'**
  String removePhoneDetail(Object name);

  /// No description provided for @remove.
  ///
  /// In tr, this message translates to:
  /// **'Kaldır'**
  String get remove;

  /// No description provided for @removePhoneFailed.
  ///
  /// In tr, this message translates to:
  /// **'Telefon henüz kaldırılamadı. İnternet bağlantınızı kontrol edin.'**
  String get removePhoneFailed;

  /// No description provided for @connectPhoneFor.
  ///
  /// In tr, this message translates to:
  /// **'{name} · Telefon bağla'**
  String connectPhoneFor(Object name);

  /// No description provided for @connectedPhone.
  ///
  /// In tr, this message translates to:
  /// **'Bağlı telefon'**
  String get connectedPhone;

  /// No description provided for @connectedOn.
  ///
  /// In tr, this message translates to:
  /// **'{day} bağlandı'**
  String connectedOn(Object day);

  /// No description provided for @phoneConnected.
  ///
  /// In tr, this message translates to:
  /// **'Telefon bağlandı'**
  String get phoneConnected;

  /// No description provided for @phoneConnectedHint.
  ///
  /// In tr, this message translates to:
  /// **'Kuruluma çocuğun telefonunda devam edin.'**
  String get phoneConnectedHint;

  /// No description provided for @codeExpiredShort.
  ///
  /// In tr, this message translates to:
  /// **'Kodun süresi doldu.'**
  String get codeExpiredShort;

  /// No description provided for @newCode.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kod al'**
  String get newCode;

  /// No description provided for @pairingSteps.
  ///
  /// In tr, this message translates to:
  /// **'Çocuğun telefonunda uygulamayı açıp Çocuk\'u seçin ve bu kodu girin. Sonra bağlantıyı buradan onaylayın.'**
  String get pairingSteps;

  /// No description provided for @pairingCodeNote.
  ///
  /// In tr, this message translates to:
  /// **'Kod 10 dakika geçerli ve tek kullanımlıktır.'**
  String get pairingCodeNote;

  /// No description provided for @helpNoticeTitle.
  ///
  /// In tr, this message translates to:
  /// **'🆘 {name} yardım istiyor'**
  String helpNoticeTitle(Object name);

  /// No description provided for @helpNoticeBody.
  ///
  /// In tr, this message translates to:
  /// **'Uygulamayı açıp çocuğunuza gördüğünüzü bildirin.'**
  String get helpNoticeBody;

  /// No description provided for @helpMistakeTitle.
  ///
  /// In tr, this message translates to:
  /// **'{name} yanlışlıkla bastı'**
  String helpMistakeTitle(Object name);

  /// No description provided for @helpMistakeBody.
  ///
  /// In tr, this message translates to:
  /// **'Yardım çağrısını kendisi iptal etti.'**
  String get helpMistakeBody;

  /// No description provided for @helpMistakeToast.
  ///
  /// In tr, this message translates to:
  /// **'{title}. Yardım çağrısını kendisi iptal etti.'**
  String helpMistakeToast(Object title);

  /// No description provided for @newPhoneNotice.
  ///
  /// In tr, this message translates to:
  /// **'{name} için yeni telefon'**
  String newPhoneNotice(Object name);

  /// No description provided for @newPhoneNoticeBody.
  ///
  /// In tr, this message translates to:
  /// **'Bağlanmak istiyor. Onaylamak için uygulamayı açın.'**
  String get newPhoneNoticeBody;

  /// No description provided for @walkieNotice.
  ///
  /// In tr, this message translates to:
  /// **'📻 {name} telsizde'**
  String walkieNotice(Object name);

  /// No description provided for @walkieNoticeBody.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmak için telsizi açın.'**
  String get walkieNoticeBody;

  /// No description provided for @walkieNoticeToast.
  ///
  /// In tr, this message translates to:
  /// **'📻 {name} telsizde, sizi bekliyor'**
  String walkieNoticeToast(Object name);

  /// No description provided for @talk.
  ///
  /// In tr, this message translates to:
  /// **'Konuş'**
  String get talk;

  /// No description provided for @nameEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Ad boş olamaz.'**
  String get nameEmpty;

  /// No description provided for @emailInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi girin.'**
  String get emailInvalid;

  /// No description provided for @phoneNoAccount.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefon numarasına bağlı bir hesap yok. E-postanızla giriş yapın; numaranızı Ayarlar → Bilgilerimi güncelle\'den ekleyebilirsiniz.'**
  String get phoneNoAccount;

  /// No description provided for @currentPasswordWrong.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut şifre hatalı.'**
  String get currentPasswordWrong;

  /// No description provided for @signInFirst.
  ///
  /// In tr, this message translates to:
  /// **'Önce giriş yapın.'**
  String get signInFirst;

  /// No description provided for @phoneInvalidExample.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir cep telefonu girin (ör. 0555 123 45 67).'**
  String get phoneInvalidExample;

  /// No description provided for @signInWrong.
  ///
  /// In tr, this message translates to:
  /// **'E-posta veya şifre hatalı.'**
  String get signInWrong;

  /// No description provided for @emailInUse.
  ///
  /// In tr, this message translates to:
  /// **'Bu e-posta ile zaten bir hesap var.'**
  String get emailInUse;

  /// No description provided for @passwordWeak.
  ///
  /// In tr, this message translates to:
  /// **'Şifre çok zayıf; en az 8 karakter, harf ve rakam kullanın.'**
  String get passwordWeak;

  /// No description provided for @signInAgainError.
  ///
  /// In tr, this message translates to:
  /// **'Güvenlik için çıkış yapıp tekrar giriş yapın.'**
  String get signInAgainError;

  /// No description provided for @codeWrong.
  ///
  /// In tr, this message translates to:
  /// **'Kod hatalı. Tekrar deneyin.'**
  String get codeWrong;

  /// No description provided for @codeExpired.
  ///
  /// In tr, this message translates to:
  /// **'Kodun süresi doldu. Yeni kod isteyin.'**
  String get codeExpired;

  /// No description provided for @linkExpired.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantının süresi doldu. Yeni kod isteyin.'**
  String get linkExpired;

  /// No description provided for @linkInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı/kod geçersiz veya daha önce kullanılmış.'**
  String get linkInvalid;

  /// No description provided for @phoneInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir cep telefonu girin.'**
  String get phoneInvalid;

  /// No description provided for @phoneInUse.
  ///
  /// In tr, this message translates to:
  /// **'Bu numara başka bir hesaba bağlı.'**
  String get phoneInUse;

  /// No description provided for @phoneSignInOff.
  ///
  /// In tr, this message translates to:
  /// **'Telefonla doğrulama henüz açık değil. E-postanızı kullanın.'**
  String get phoneSignInOff;

  /// No description provided for @smsLimit.
  ///
  /// In tr, this message translates to:
  /// **'SMS sınırına ulaşıldı. Biraz sonra tekrar deneyin.'**
  String get smsLimit;

  /// No description provided for @noInternet.
  ///
  /// In tr, this message translates to:
  /// **'İnternet bağlantısı yok.'**
  String get noInternet;

  /// No description provided for @tooManyTries.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme yapıldı. Biraz sonra tekrar deneyin.'**
  String get tooManyTries;

  /// No description provided for @unknownProblem.
  ///
  /// In tr, this message translates to:
  /// **'Bir sorun oluştu ({code}).'**
  String unknownProblem(Object code);

  /// No description provided for @pairingCodeFailed.
  ///
  /// In tr, this message translates to:
  /// **'Eşleştirme kodu üretilemedi, tekrar deneyin.'**
  String get pairingCodeFailed;

  /// No description provided for @codeInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Kod geçersiz. Yeni kod isteyin.'**
  String get codeInvalid;

  /// No description provided for @codeWait.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kod için {seconds} saniye bekleyin.'**
  String codeWait(Object seconds);

  /// No description provided for @passwordShort.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az 8 karakter olmalı.'**
  String get passwordShort;

  /// No description provided for @passwordNoLetter.
  ///
  /// In tr, this message translates to:
  /// **'Şifrede en az bir harf olmalı.'**
  String get passwordNoLetter;

  /// No description provided for @passwordNoDigit.
  ///
  /// In tr, this message translates to:
  /// **'Şifrede en az bir rakam olmalı.'**
  String get passwordNoDigit;

  /// No description provided for @pinEasy.
  ///
  /// In tr, this message translates to:
  /// **'Bu PIN kolay tahmin edilir, başka bir PIN seçin.'**
  String get pinEasy;

  /// No description provided for @codeLocked.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla yanlış deneme. Yeni kod isteyin.'**
  String get codeLocked;

  /// No description provided for @demoNewEmail.
  ///
  /// In tr, this message translates to:
  /// **'📧 Yeni e-posta'**
  String get demoNewEmail;

  /// No description provided for @demoNewSms.
  ///
  /// In tr, this message translates to:
  /// **'💬 Yeni SMS'**
  String get demoNewSms;

  /// No description provided for @demoCodeBody.
  ///
  /// In tr, this message translates to:
  /// **'Autism Support doğrulama kodunuz: {code}. Bu kodu kimseyle paylaşmayın.'**
  String demoCodeBody(Object code);

  /// No description provided for @talkOfferCalmVideo.
  ///
  /// In tr, this message translates to:
  /// **'Sakin bir video izleyebiliriz.'**
  String get talkOfferCalmVideo;

  /// No description provided for @talkHello.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba {name}! Ben Bulut. Bugün nasıl hissediyorsun? Bana söyleyebilir ya da aşağıdaki resimlerden birini seçebilirsin.'**
  String talkHello(Object name);

  /// No description provided for @talkHelloHappy.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba {name}! Mutlu olduğunu duymak beni çok sevindirdi. Bugün seni ne mutlu etti?'**
  String talkHelloHappy(Object name);

  /// No description provided for @talkHelloCalm.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba {name}. Sakin hissetmen ne güzel. Birlikte biraz sohbet edelim mi?'**
  String talkHelloCalm(Object name);

  /// No description provided for @talkHelloSad.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba {name}. Üzgün hissettiğini söyledin. Bu çok normal. Ben yanındayım. İstersen birlikte yavaşça nefes alalım.'**
  String talkHelloSad(Object name);

  /// No description provided for @talkHelloAngry.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba {name}. Kızgın hissediyorsun. Kızmak da bir duygudur, sorun değil. Hadi birlikte yavaşça nefes alalım.'**
  String talkHelloAngry(Object name);

  /// No description provided for @talkHelloScared.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba {name}. Korktuğunu söyledin. Şu an güvendesin, ben buradayım. {offer}'**
  String talkHelloScared(Object name, Object offer);

  /// No description provided for @talkHelloTired.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba {name}. Yorgun hissediyorsun. Biraz dinlenelim mi? {offer}'**
  String talkHelloTired(Object name, Object offer);

  /// No description provided for @talkOfferBreath.
  ///
  /// In tr, this message translates to:
  /// **'İstersen birlikte yavaşça nefes alalım.'**
  String get talkOfferBreath;

  /// No description provided for @talkOfferFamily.
  ///
  /// In tr, this message translates to:
  /// **'İstersen ailenle konuşabilirsin.'**
  String get talkOfferFamily;

  /// No description provided for @talkTellByWalkie.
  ///
  /// In tr, this message translates to:
  /// **'{need} Telsizle ailene söyleyebilirsin.'**
  String talkTellByWalkie(Object need);

  /// No description provided for @talkTellByHelp.
  ///
  /// In tr, this message translates to:
  /// **'{need} Yardım düğmesiyle ailene haber verebilirsin.'**
  String talkTellByHelp(Object need);

  /// No description provided for @talkClosed.
  ///
  /// In tr, this message translates to:
  /// **'Bu bölüm şu an kapalı. İstersen biraz sohbet edelim ya da birlikte yavaşça nefes alalım.'**
  String get talkClosed;

  /// No description provided for @talkBoredNothing.
  ///
  /// In tr, this message translates to:
  /// **'Sıkıldın mı? Bana bugün ne yaptığını anlatabilirsin. Ya da birlikte yavaşça nefes alalım.'**
  String get talkBoredNothing;

  /// No description provided for @talkBored.
  ///
  /// In tr, this message translates to:
  /// **'Sıkıldın mı?'**
  String get talkBored;

  /// No description provided for @talkBoredGame.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte bir oyun oynayabiliriz.'**
  String get talkBoredGame;

  /// No description provided for @talkBoredVideo.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir video izleyebiliriz.'**
  String get talkBoredVideo;

  /// No description provided for @talkNegated.
  ///
  /// In tr, this message translates to:
  /// **'Bunu bana söylediğin için teşekkür ederim. Şu an nasıl hissediyorsun? Aşağıdaki resimlerden birini seçebilirsin.'**
  String get talkNegated;

  /// No description provided for @talkRefused.
  ///
  /// In tr, this message translates to:
  /// **'Tamam, sorun değil. İstediğin zaman buradayım. Başka bir şey anlatmak ister misin?'**
  String get talkRefused;

  /// No description provided for @talkEmpty1.
  ///
  /// In tr, this message translates to:
  /// **'Seni dinliyorum. Hazır olduğunda konuşabilirsin.'**
  String get talkEmpty1;

  /// No description provided for @talkEmpty2.
  ///
  /// In tr, this message translates to:
  /// **'Acele etme. İstersen aşağıdaki resimlerden birini seçebilirsin.'**
  String get talkEmpty2;

  /// No description provided for @talkNeedsHelp.
  ///
  /// In tr, this message translates to:
  /// **'Bunu bana söylediğin için teşekkür ederim. Ailene hemen haber verebiliriz. Yardım düğmesine basabilirsin.'**
  String get talkNeedsHelp;

  /// No description provided for @talkTooMuch.
  ///
  /// In tr, this message translates to:
  /// **'Etraf sana çok fazla gelmiş olabilir. Bu çok normal. Sessiz bir yere geçebilir ya da kulaklarını kapatabilirsin. İstersen birlikte nefes alalım.'**
  String get talkTooMuch;

  /// No description provided for @talkSad1.
  ///
  /// In tr, this message translates to:
  /// **'Üzgün hissettiğini anlıyorum. Üzgün olmak normaldir. Ben buradayım, seni dinliyorum.'**
  String get talkSad1;

  /// No description provided for @talkSad2.
  ///
  /// In tr, this message translates to:
  /// **'Üzüldüğünü söylediğin için teşekkür ederim. İstersen neden üzüldüğünü anlatabilirsin. İstersen de birlikte nefes alalım.'**
  String get talkSad2;

  /// No description provided for @talkScared.
  ///
  /// In tr, this message translates to:
  /// **'Korktuğunu söyledin. Şu an güvendesin. Ben buradayım. {offer}'**
  String talkScared(Object offer);

  /// No description provided for @talkAngry.
  ///
  /// In tr, this message translates to:
  /// **'Kızgın hissediyorsun. Kızmak da bir duygudur, sorun değil. Hadi birlikte yavaşça nefes alalım. Ellerini sıkıp bırakmak da iyi gelebilir.'**
  String get talkAngry;

  /// No description provided for @talkRestVideo.
  ///
  /// In tr, this message translates to:
  /// **'Sakin bir video izleyebilir ya da gözlerini biraz kapatabilirsin.'**
  String get talkRestVideo;

  /// No description provided for @talkRestEyes.
  ///
  /// In tr, this message translates to:
  /// **'Gözlerini biraz kapatabilirsin.'**
  String get talkRestEyes;

  /// No description provided for @talkTired.
  ///
  /// In tr, this message translates to:
  /// **'Yorulmuşsun. Biraz dinlenmek çok iyi gelir. {offer}'**
  String talkTired(Object offer);

  /// No description provided for @talkHungry.
  ///
  /// In tr, this message translates to:
  /// **'Karnın acıkmış olabilir.'**
  String get talkHungry;

  /// No description provided for @talkThirsty.
  ///
  /// In tr, this message translates to:
  /// **'Susamışsın. Su içmek iyi gelir.'**
  String get talkThirsty;

  /// No description provided for @talkToilet.
  ///
  /// In tr, this message translates to:
  /// **'Tuvalete gitmen gerekiyor.'**
  String get talkToilet;

  /// No description provided for @talkHug.
  ///
  /// In tr, this message translates to:
  /// **'Sana kocaman, sıcacık bir sarılma gönderiyorum. Ailene sarılmak da çok iyi gelir.'**
  String get talkHug;

  /// No description provided for @talkMissFamily.
  ///
  /// In tr, this message translates to:
  /// **'Aileni özlemiş olabilirsin.'**
  String get talkMissFamily;

  /// No description provided for @talkGames.
  ///
  /// In tr, this message translates to:
  /// **'Oyun oynamak çok güzel bir fikir! Oyunlar bölümüne gidebiliriz.'**
  String get talkGames;

  /// No description provided for @talkVideos.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte bir video izleyebiliriz. Videolar bölümünde güzel videolar var.'**
  String get talkVideos;

  /// No description provided for @talkCalmDown.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte sakinleşelim. Yavaşça nefes alıp vereceğiz.'**
  String get talkCalmDown;

  /// No description provided for @talkAskPlay.
  ///
  /// In tr, this message translates to:
  /// **'Birlikte oyun oynamak ister misin?'**
  String get talkAskPlay;

  /// No description provided for @talkAskMore.
  ///
  /// In tr, this message translates to:
  /// **'Biraz daha anlatır mısın?'**
  String get talkAskMore;

  /// No description provided for @talkHappy1.
  ///
  /// In tr, this message translates to:
  /// **'Bunu duyduğuma çok sevindim! Mutlu olduğunda ben de mutlu oluyorum. Bugün en çok neyi sevdin?'**
  String get talkHappy1;

  /// No description provided for @talkHappy2.
  ///
  /// In tr, this message translates to:
  /// **'Ne güzel! Gülümsediğini hayal ediyorum. {question}'**
  String talkHappy2(Object question);

  /// No description provided for @talkLove.
  ///
  /// In tr, this message translates to:
  /// **'Ben de seninle konuşmayı çok seviyorum.'**
  String get talkLove;

  /// No description provided for @talkGreeting.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba {name}! Seni görmek çok güzel. Bugün nasılsın?'**
  String talkGreeting(Object name);

  /// No description provided for @talkWelcome.
  ///
  /// In tr, this message translates to:
  /// **'Rica ederim. Seninle konuşmak çok güzel.'**
  String get talkWelcome;

  /// No description provided for @talkGoodbye.
  ///
  /// In tr, this message translates to:
  /// **'Hoşça kal {name}. Ne zaman istersen buradayım.'**
  String talkGoodbye(Object name);

  /// No description provided for @talkLetsStart.
  ///
  /// In tr, this message translates to:
  /// **'Harika. Hadi başlayalım.'**
  String get talkLetsStart;

  /// No description provided for @talkWhatElse.
  ///
  /// In tr, this message translates to:
  /// **'Tamam. Başka ne anlatmak istersin?'**
  String get talkWhatElse;

  /// No description provided for @talkUnknown1.
  ///
  /// In tr, this message translates to:
  /// **'Seni dinliyorum. Biraz daha anlatır mısın?'**
  String get talkUnknown1;

  /// No description provided for @talkUnknown2.
  ///
  /// In tr, this message translates to:
  /// **'Anladım. Bunu bana söylediğin için teşekkür ederim. İstersen aşağıdaki resimlerden birini seçebilirsin.'**
  String get talkUnknown2;

  /// No description provided for @talkUnknown3.
  ///
  /// In tr, this message translates to:
  /// **'Seninle konuşmak çok güzel. Şu an nasıl hissediyorsun?'**
  String get talkUnknown3;

  /// No description provided for @guideHello.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba.'**
  String get guideHello;

  /// No description provided for @guideHelloName.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba {name}.'**
  String guideHelloName(Object name);

  /// No description provided for @guideIAmHere.
  ///
  /// In tr, this message translates to:
  /// **'Ben Bulut. Yanındayım.'**
  String get guideIAmHere;

  /// No description provided for @guideUntilFamily.
  ///
  /// In tr, this message translates to:
  /// **'Ailen gelene kadar birlikte vakit geçirelim.'**
  String get guideUntilFamily;

  /// No description provided for @guideWhatNow.
  ///
  /// In tr, this message translates to:
  /// **'Ne yapalım?'**
  String get guideWhatNow;

  /// No description provided for @guideGlad.
  ///
  /// In tr, this message translates to:
  /// **'Bunu duyduğuma sevindim.'**
  String get guideGlad;

  /// No description provided for @guideHeard.
  ///
  /// In tr, this message translates to:
  /// **'Seni duydum.'**
  String get guideHeard;

  /// No description provided for @guideNoHurry.
  ///
  /// In tr, this message translates to:
  /// **'Acele yok. Ben buradayım.'**
  String get guideNoHurry;

  /// No description provided for @guideQuietly.
  ///
  /// In tr, this message translates to:
  /// **'Ben sessizce yanındayım.'**
  String get guideQuietly;

  /// No description provided for @guideStory.
  ///
  /// In tr, this message translates to:
  /// **'Sana bir masal anlatayım. Dinlemen yeter.'**
  String get guideStory;

  /// No description provided for @guideOkay.
  ///
  /// In tr, this message translates to:
  /// **'Tamam, sorun değil.'**
  String get guideOkay;

  /// No description provided for @videoHandsAbout.
  ///
  /// In tr, this message translates to:
  /// **'El yıkamanın adımlarını sırayla öğrenelim.'**
  String get videoHandsAbout;

  /// No description provided for @videoTeethAbout.
  ///
  /// In tr, this message translates to:
  /// **'Diş fırçalamayı adım adım yapalım.'**
  String get videoTeethAbout;

  /// No description provided for @videoFeelingsAbout.
  ///
  /// In tr, this message translates to:
  /// **'Mutlu, üzgün, kızgın, korkmuş ve sakin yüzleri tanıyalım.'**
  String get videoFeelingsAbout;

  /// No description provided for @videoBreathingAbout.
  ///
  /// In tr, this message translates to:
  /// **'Yavaş nefesle sakinleşmeyi öğrenelim.'**
  String get videoBreathingAbout;

  /// No description provided for @videoHelloAbout.
  ///
  /// In tr, this message translates to:
  /// **'Biriyle karşılaşınca nasıl selam verebiliriz?'**
  String get videoHelloAbout;

  /// No description provided for @voiceHeard.
  ///
  /// In tr, this message translates to:
  /// **'dinlendi'**
  String get voiceHeard;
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
