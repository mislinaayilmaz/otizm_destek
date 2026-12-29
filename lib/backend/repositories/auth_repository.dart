import 'package:otizm_destek/backend/models/parent_user.dart';
import 'package:otizm_destek/backend/models/verification.dart';

/// E-posta değişikliğinin sonucu.
enum EmailChange {
  /// Adres hemen değişti (demo).
  done,

  /// Yeni adrese doğrulama bağlantısı gitti; onaylanınca değişir (Firebase).
  pendingVerification,
}

/// Ebeveyn hesabı işlemleri.
///
/// Hatalar `AppException` olarak, kullanıcıya gösterilebilecek Türkçe
/// mesajla fırlatılır.
abstract class AuthRepository {
  ParentUser? get currentUser;

  Stream<ParentUser?> authStateChanges();

  Future<ParentUser> signIn({required String email, required String password});

  /// Doğrulanmış telefona giriş kodu gönderir. Güvenlik için numaranın kayıtlı
  /// olup olmadığı söylenmez.
  Future<CodeChallenge> requestSignInCode(String phone);

  Future<ParentUser> signInWithCode(CodeChallenge challenge, String code);

  Future<ParentUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();

  /// Giriş yapmış ebeveynin şifresini doğrular; yanlışsa hata fırlatır.
  Future<void> confirmPassword(String password);

  // --- Bilgilerimi güncelle (giriş yapmış ebeveyn) ---

  Future<void> updateName(String name);

  /// Güvenlik için mevcut şifre istenir.
  Future<EmailChange> changeEmail({
    required String newEmail,
    required String currentPassword,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Telefonu hesaba eklemek için SMS kodu gönderir.
  Future<CodeChallenge> sendPhoneCode(String phone);

  /// Kod doğruysa telefon hesaba eklenir.
  Future<void> confirmPhone(CodeChallenge challenge, String code);

  // --- Şifremi unuttum (giriş yapmamış kullanıcı) ---

  /// Kayıtlı e-postaya veya doğrulanmış telefona kod gönderir. Güvenlik için
  /// adresin kayıtlı olup olmadığı söylenmez.
  Future<CodeChallenge> requestPasswordReset(
    CodeChannel channel,
    String destination,
  );

  /// Kod doğruysa yeni şifre geçerli olur. [CodeDelivery.emailLink] için
  /// kullanılmaz: orada şifre, bağlantının açtığı sayfada değişir.
  Future<void> resetPassword(
    CodeChallenge challenge,
    String code,
    String newPassword,
  );
}
