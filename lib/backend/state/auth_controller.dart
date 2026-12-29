import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/parent_user.dart';
import 'package:otizm_destek/backend/models/verification.dart';
import 'package:otizm_destek/backend/repositories/auth_repository.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/utils/app_exception.dart';

/// Giriş yapmış ebeveyn; `null` ise oturum yok.
class AuthController extends Notifier<ParentUser?> {
  @override
  ParentUser? build() {
    final repository = ref.watch(authRepositoryProvider);
    final subscription = repository.authStateChanges().listen((user) {
      state = user;
    });
    ref.onDispose(subscription.cancel);
    return repository.currentUser;
  }

  /// Ebeveyn bu açılışta şifresini girdi mi? Girdiyse ilk PIN'ini hemen
  /// belirleyebilir; yalnızca açık kalmış bir oturum buna yetmez.
  bool passwordEntered = false;

  /// Yeniden giriş istenen hesabın e-postası; giriş ekranında hazır yazılır.
  String? emailToSignInAgain;

  /// Başarılıysa `null`, değilse kullanıcıya gösterilecek hata mesajı döner.
  Future<String?> signIn(String email, String password) => _enter(
    (repository) => repository.signIn(email: email, password: password),
  );

  /// Telefona gelen kodla giriş.
  Future<String?> signInWithCode(CodeChallenge challenge, String code) =>
      _enter((repository) => repository.signInWithCode(challenge, code));

  Future<String?> register(String name, String email, String password) =>
      _enter(
        (repository) =>
            repository.register(name: name, email: email, password: password),
      );

  /// Firebase oturum haberini işlem bitmeden yayınlar ve kilit ekranı o anda
  /// açılır; [passwordEntered] bu yüzden işlemden önce yazılır, başarısızsa
  /// geri alınır.
  Future<String?> _enter(
    Future<ParentUser> Function(AuthRepository repository) action,
  ) async {
    passwordEntered = true;
    final problem = await _run(
      () async => state = await action(ref.read(authRepositoryProvider)),
    );
    if (problem == null) {
      emailToSignInAgain = null;
    } else {
      passwordEntered = false;
    }
    return problem;
  }

  /// Oturum açık kalmış ama bu telefonda PIN belirlenmemiş: ebeveyn yeniden
  /// giriş yapar. Şifresini unuttuysa giriş ekranından yeniler.
  Future<void> askToSignInAgain() async {
    final email = state?.email;
    await signOut();
    emailToSignInAgain = email;
  }

  Future<void> signOut() {
    passwordEntered = false;
    emailToSignInAgain = null;
    return ref.read(authRepositoryProvider).signOut();
  }

  /// Profil, telefon ve şifre işlemleri için: başarılıysa `null`, değilse
  /// kullanıcıya gösterilecek hata mesajı.
  Future<String?> attempt(Future<void> Function(AuthRepository repo) action) =>
      _run(() => action(ref.read(authRepositoryProvider)));

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      return null;
    } on AppException catch (e) {
      return e.message;
    }
  }
}

final authControllerProvider = NotifierProvider<AuthController, ParentUser?>(
  AuthController.new,
);
