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
