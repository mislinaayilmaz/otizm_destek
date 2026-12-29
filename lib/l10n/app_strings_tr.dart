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
}
