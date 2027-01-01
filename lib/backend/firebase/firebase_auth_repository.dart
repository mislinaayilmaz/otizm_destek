import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:otizm_destek/backend/logic/credential_rules.dart';
import 'package:otizm_destek/backend/logic/verification_code.dart';
import 'package:otizm_destek/backend/models/parent_user.dart';
import 'package:otizm_destek/backend/models/verification.dart';
import 'package:otizm_destek/backend/repositories/auth_repository.dart';
import 'package:otizm_destek/backend/utils/app_exception.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

import 'firestore_refs.dart';

/// Ebeveyn hesapları: Firebase Authentication.
///
/// - Giriş: e-posta/şifre ya da doğrulanmış telefona gelen SMS kodu. Çocuk cihazları anonim oturum kullanır
///   (bkz. FirestoreChildRepository.pairDevice); anonim kullanıcılar ebeveyn sayılmaz.
/// - Telefon doğrulama ve telefonla şifre sıfırlama: Firebase Phone Auth (SMS kodu).
/// - E-postayla şifre sıfırlama: Firebase'in e-postasındaki bağlantı, yeni
///   şifrenin yazılacağı sayfayı açar.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._refs, this._strings);

  /// Telefonla şifre sıfırlama ayrı bir Firebase oturumunda yapılır; böylece
  /// doğrulama sırasında ana oturum açılıp kapanmaz.
  static const _resetAppName = 'sifre-sifirlama';

  final FirebaseAuth _auth;
  final FirestoreRefs _refs;

  /// Hata mesajları, telefonda o an seçili dilde.
  final AppStrings Function() _strings;

  @override
  ParentUser? get currentUser => _toParent(_auth.currentUser);

  @override
  Stream<ParentUser?> authStateChanges() => _auth.userChanges().map(_toParent);

  @override
  Future<ParentUser> signIn({
    required String email,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _toParent(credential.user)!;
  });

  @override
  Future<CodeChallenge> requestSignInCode(String phone) => _guard(() async {
    final normalized = _phone(phone);
    await _auth.setLanguageCode('tr');
    return _phoneChallenge(await _sendSms(_auth, normalized), normalized);
  });

  @override
  Future<ParentUser> signInWithCode(CodeChallenge challenge, String code) =>
      _guard(
        () async => _toParent(await _ownerOfPhone(_auth, challenge, code))!,
      );

  @override
  Future<ParentUser> register({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final problem = CredentialRules.passwordProblem(password, _strings());
    if (problem != null) throw AppException(problem);
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    await user.updateDisplayName(name.trim());
    final parent = ParentUser(
      id: user.uid,
      name: name.trim(),
      email: user.email ?? email.trim(),
    );
    await _refs.parents.doc(parent.id).set(parent.toMap());
    return parent;
  });

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> confirmPassword(String password) =>
      _guard(() => _reauthenticate(password));

  // --- Bilgilerimi güncelle ---

  @override
  Future<void> updateName(String name) => _guard(() async {
    if (name.trim().isEmpty) throw AppException(_strings().nameEmpty);
    final user = _requireUser();
    await user.updateDisplayName(name.trim());
    await _refs.parents.doc(user.uid).set({
      'name': name.trim(),
    }, SetOptions(merge: true));
  });

  @override
  Future<EmailChange> changeEmail({
    required String newEmail,
    required String currentPassword,
  }) => _guard(() async {
    if (!CredentialRules.isEmail(newEmail)) {
      throw AppException(_strings().emailInvalid);
    }
    final user = await _reauthenticate(currentPassword);
    await _auth.setLanguageCode('tr');
    // Adres, yeni adrese giden bağlantı onaylanınca değişir.
    await user.verifyBeforeUpdateEmail(newEmail.trim().toLowerCase());
    return EmailChange.pendingVerification;
  });

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _guard(() async {
    final problem = CredentialRules.passwordProblem(newPassword, _strings());
    if (problem != null) throw AppException(problem);
    final user = await _reauthenticate(currentPassword);
    await user.updatePassword(newPassword);
  });

  @override
  Future<CodeChallenge> sendPhoneCode(String phone) => _guard(() async {
    _requireUser();
    final normalized = _phone(phone);
    final verificationId = await _sendSms(_auth, normalized);
    return _phoneChallenge(verificationId, normalized);
  });

  @override
  Future<void> confirmPhone(CodeChallenge challenge, String code) =>
      _guard(() async {
        final user = _requireUser();
        await user.updatePhoneNumber(
          PhoneAuthProvider.credential(
            verificationId: challenge.id,
            smsCode: code.trim(),
          ),
        );
        await _refs.parents.doc(user.uid).set({
          'phone': _auth.currentUser?.phoneNumber,
        }, SetOptions(merge: true));
      });

  // --- Şifremi unuttum ---

  @override
  Future<CodeChallenge> requestPasswordReset(
    CodeChannel channel,
    String destination,
  ) => _guard(() async {
    switch (channel) {
      case CodeChannel.email:
        final email = destination.trim().toLowerCase();
        if (!CredentialRules.isEmail(email)) {
          throw AppException(_strings().emailInvalid);
        }
        await _auth.setLanguageCode('tr');
        try {
          await _auth.sendPasswordResetEmail(email: email);
        } on FirebaseAuthException catch (e) {
          // Kayıtlı olmayan adres için de aynı ekran: hangi adresin kayıtlı
          // olduğu deneyerek öğrenilemesin.
          if (e.code != 'user-not-found') rethrow;
        }
        return CodeChallenge(
          id: email,
          channel: channel,
          delivery: CodeDelivery.emailLink,
          maskedDestination: CredentialRules.mask(email),
          resendAvailableAt: DateTime.now().add(
            VerificationCodePolicy.resendCooldown,
          ),
        );
      case CodeChannel.phone:
        final phone = _phone(destination);
        final verificationId = await _sendSms(await _resetAuth(), phone);
        return _phoneChallenge(verificationId, phone);
    }
  });

  @override
  Future<void> resetPassword(
    CodeChallenge challenge,
    String code,
    String newPassword,
  ) => _guard(() async {
    final problem = CredentialRules.passwordProblem(newPassword, _strings());
    if (problem != null) throw AppException(problem);
    final auth = await _resetAuth();
    final user = await _ownerOfPhone(auth, challenge, code);
    await user.updatePassword(newPassword);
    await auth.signOut();
  });

  // --- Yardımcılar ---

  /// Koddaki numaranın bağlı olduğu ebeveyn hesabını açar.
  Future<User> _ownerOfPhone(
    FirebaseAuth auth,
    CodeChallenge challenge,
    String code,
  ) async {
    final result = await auth.signInWithCredential(
      PhoneAuthProvider.credential(
        verificationId: challenge.id,
        smsCode: code.trim(),
      ),
    );
    final user = result.user!;
    // Numara bir ebeveyn hesabına bağlı değilse Firebase yeni bir telefon
    // hesabı açar; onu hemen silip açıklama gösteriyoruz.
    if (user.email == null) {
      await user.delete();
      throw AppException(_strings().phoneNoAccount);
    }
    return user;
  }

  Future<FirebaseAuth> _resetAuth() async {
    final app = Firebase.apps.any((a) => a.name == _resetAppName)
        ? Firebase.app(_resetAppName)
        : await Firebase.initializeApp(
            name: _resetAppName,
            options: Firebase.app().options,
          );
    final auth = FirebaseAuth.instanceFor(app: app);
    await auth.setLanguageCode('tr');
    return auth;
  }

  /// SMS kodu gönderir ve doğrulama oturumunun kimliğini döner.
  Future<String> _sendSms(FirebaseAuth auth, String phone) {
    final sent = Completer<String>();
    auth.verifyPhoneNumber(
      phoneNumber: phone,
      timeout: VerificationCodePolicy.resendCooldown,
      verificationCompleted: (_) {},
      verificationFailed: (e) {
        if (!sent.isCompleted) sent.completeError(AppException(_message(e)));
      },
      codeSent: (verificationId, _) {
        if (!sent.isCompleted) sent.complete(verificationId);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
    return sent.future;
  }

  CodeChallenge _phoneChallenge(String verificationId, String phone) =>
      CodeChallenge(
        id: verificationId,
        channel: CodeChannel.phone,
        delivery: CodeDelivery.sixDigitCode,
        maskedDestination: CredentialRules.mask(phone),
        resendAvailableAt: DateTime.now().add(
          VerificationCodePolicy.resendCooldown,
        ),
      );

  Future<User> _reauthenticate(String password) async {
    final user = _requireUser();
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: password),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw AppException(_strings().currentPasswordWrong);
      }
      rethrow;
    }
    return user;
  }

  User _requireUser() {
    final user = _auth.currentUser;
    if (user == null || user.isAnonymous) {
      throw AppException(_strings().signInFirst);
    }
    return user;
  }

  String _phone(String input) {
    final normalized = CredentialRules.normalizeTrPhone(input);
    if (normalized == null) {
      throw AppException(_strings().phoneInvalidExample);
    }
    return normalized;
  }

  /// Firebase hatalarını Türkçe mesaja çevirir.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e));
    }
  }

  /// E-postası olmayan oturum ebeveyn hesabı değildir: çocuk telefonunun
  /// anonim oturumu ya da hesaba bağlı olmayan bir numara.
  ParentUser? _toParent(User? user) {
    if (user == null || user.isAnonymous || user.email == null) return null;
    return ParentUser(
      id: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
      phone: user.phoneNumber,
    );
  }

  String _message(FirebaseAuthException e) => switch (e.code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => _strings().signInWrong,
    'invalid-email' => _strings().emailInvalid,
    'email-already-in-use' => _strings().emailInUse,
    'weak-password' => _strings().passwordWeak,
    'requires-recent-login' => _strings().signInAgainError,
    'invalid-verification-code' => _strings().codeWrong,
    'session-expired' || 'code-expired' => _strings().codeExpired,
    'expired-action-code' => _strings().linkExpired,
    'invalid-action-code' => _strings().linkInvalid,
    'invalid-phone-number' => _strings().phoneInvalid,
    'credential-already-in-use' ||
    'account-exists-with-different-credential' => _strings().phoneInUse,
    'operation-not-allowed' => _strings().phoneSignInOff,
    'quota-exceeded' => _strings().smsLimit,
    'network-request-failed' => _strings().noInternet,
    'too-many-requests' => _strings().tooManyTries,
    _ => _strings().unknownProblem(e.code),
  };
}
