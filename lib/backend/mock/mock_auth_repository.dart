import 'dart:async';

import 'package:otizm_destek/backend/logic/credential_rules.dart';
import 'package:otizm_destek/backend/logic/verification_code.dart';
import 'package:otizm_destek/backend/models/parent_user.dart';
import 'package:otizm_destek/backend/models/verification.dart';
import 'package:otizm_destek/backend/repositories/auth_repository.dart';
import 'package:otizm_destek/backend/utils/app_exception.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

import 'mock_database.dart';

/// Demo hesap işlemleri. Doğrulama kodları gerçekten üretilir ve
/// [onCodeSent] ile "SMS / e-posta gelmiş gibi" gösterilir.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._db, {this.onCodeSent});

  final MockDatabase _db;

  /// Kodun "ulaştırılması" (demo: cihazda bildirim).
  final void Function(String destination, String code)? onCodeSent;

  final _authChanges = StreamController<ParentUser?>.broadcast();
  ParentUser? _currentUser;

  @override
  ParentUser? get currentUser => _currentUser;

  @override
  Stream<ParentUser?> authStateChanges() => _authChanges.stream;

  @override
  Future<ParentUser> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_db.passwordsByEmail[normalized] != password) {
      throw const AppException('E-posta veya şifre hatalı.');
    }
    final user = _db.parents.values.firstWhere((p) => p.email == normalized);
    _setUser(user);
    return user;
  }

  @override
  Future<CodeChallenge> requestSignInCode(String phone) =>
      requestPasswordReset(CodeChannel.phone, phone);

  @override
  Future<ParentUser> signInWithCode(
    CodeChallenge challenge,
    String code,
  ) async {
    final user = _accountWithPhone(_verify(challenge, code));
    if (user == null) {
      throw const AppException('Kod geçersiz. Yeni kod isteyin.');
    }
    _setUser(user);
    return user;
  }

  @override
  Future<ParentUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (!CredentialRules.isEmail(normalized)) {
      throw const AppException('Geçerli bir e-posta adresi girin.');
    }
    if (_db.passwordsByEmail.containsKey(normalized)) {
      throw const AppException('Bu e-posta ile zaten bir hesap var.');
    }
    final problem = CredentialRules.passwordProblem(password);
    if (problem != null) throw AppException(problem);
    final user = ParentUser(
      id: IdGenerator.id('parent'),
      name: name.trim(),
      email: normalized,
    );
    _db.parents[user.id] = user;
    _db.passwordsByEmail[normalized] = password;
    _setUser(user);
    return user;
  }

  @override
  Future<void> signOut() async => _setUser(null);

  @override
  Future<void> confirmPassword(String password) async =>
      _checkPassword(_requireUser(), password);

  // --- Bilgilerimi güncelle ---

  @override
  Future<void> updateName(String name) async {
    final user = _requireUser();
    if (name.trim().isEmpty) throw const AppException('Ad boş olamaz.');
    _save(user.copyWith(name: name.trim()));
  }

  @override
  Future<EmailChange> changeEmail({
    required String newEmail,
    required String currentPassword,
  }) async {
    final user = _requireUser();
    _checkPassword(user, currentPassword);
    final normalized = newEmail.trim().toLowerCase();
    if (!CredentialRules.isEmail(normalized)) {
      throw const AppException('Geçerli bir e-posta adresi girin.');
    }
    if (_db.passwordsByEmail.containsKey(normalized)) {
      throw const AppException('Bu e-posta ile zaten bir hesap var.');
    }
    _db.passwordsByEmail[normalized] = _db.passwordsByEmail.remove(user.email)!;
    _save(user.copyWith(email: normalized));
    return EmailChange.done;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _requireUser();
    _checkPassword(user, currentPassword);
    final problem = CredentialRules.passwordProblem(newPassword);
    if (problem != null) throw AppException(problem);
    _db.passwordsByEmail[user.email] = newPassword;
  }

  @override
  Future<CodeChallenge> sendPhoneCode(String phone) async {
    final user = _requireUser();
    final normalized = _phone(phone);
    final owner = _accountWithPhone(normalized);
    if (owner != null && owner.id != user.id) {
      throw const AppException('Bu numara başka bir hesaba bağlı.');
    }
    return _issue(CodeChannel.phone, normalized, deliver: true);
  }

  @override
  Future<void> confirmPhone(CodeChallenge challenge, String code) async {
    final user = _requireUser();
    final phone = _verify(challenge, code);
    _save(user.copyWith(phone: phone));
  }

  // --- Şifremi unuttum ---

  @override
  Future<CodeChallenge> requestPasswordReset(
    CodeChannel channel,
    String destination,
  ) async {
    final normalized = switch (channel) {
      CodeChannel.email => destination.trim().toLowerCase(),
      CodeChannel.phone => _phone(destination),
    };
    if (channel == CodeChannel.email && !CredentialRules.isEmail(normalized)) {
      throw const AppException('Geçerli bir e-posta adresi girin.');
    }
    final exists = switch (channel) {
      CodeChannel.email => _db.passwordsByEmail.containsKey(normalized),
      CodeChannel.phone => _accountWithPhone(normalized) != null,
    };
    // Kayıtlı olmayan adrese kod gitmez ama ekran aynı görünür:
    // böylece hangi adresin kayıtlı olduğu deneyerek öğrenilemez.
    return _issue(channel, normalized, deliver: exists);
  }

  @override
  Future<void> resetPassword(
    CodeChallenge challenge,
    String code,
    String newPassword,
  ) async {
    final problem = CredentialRules.passwordProblem(newPassword);
    if (problem != null) throw AppException(problem);
    final destination = _verify(challenge, code);
    final email = switch (challenge.channel) {
      CodeChannel.email => destination,
      CodeChannel.phone => _accountWithPhone(destination)?.email,
    };
    if (email == null || !_db.passwordsByEmail.containsKey(email)) {
      throw const AppException('Kod geçersiz. Yeni kod isteyin.');
    }
    _db.passwordsByEmail[email] = newPassword;
  }

  // --- Yardımcılar ---

  CodeChallenge _issue(
    CodeChannel channel,
    String destination, {
    required bool deliver,
  }) {
    final codes = _db.verificationCodes;
    final issued = codes.issue(destination);
    if (issued == null) {
      final wait = codes
          .resendAvailableAt(destination)
          .difference(DateTime.now());
      throw AppException(
        'Yeni kod için ${wait.inSeconds + 1} saniye bekleyin.',
      );
    }
    if (deliver) {
      _db.sentCodes.add((destination: destination, code: issued.code));
      onCodeSent?.call(destination, issued.code);
    }
    return CodeChallenge(
      id: deliver ? issued.id : 'yok_${issued.id}',
      channel: channel,
      delivery: CodeDelivery.sixDigitCode,
      maskedDestination: CredentialRules.mask(destination),
      resendAvailableAt: codes.resendAvailableAt(destination),
    );
  }

  /// Kod doğruysa ait olduğu adresi döner; değilse açıklamalı hata.
  String _verify(CodeChallenge challenge, String code) {
    final codes = _db.verificationCodes;
    final result = codes.check(challenge.id, code);
    if (result != CodeCheck.ok) throw AppException(codeCheckMessage(result));
    return codes.destinationOf(challenge.id)!;
  }

  String _phone(String input) {
    final normalized = CredentialRules.normalizeTrPhone(input);
    if (normalized == null) {
      throw const AppException(
        'Geçerli bir cep telefonu girin (ör. 0555 123 45 67).',
      );
    }
    return normalized;
  }

  ParentUser? _accountWithPhone(String phone) {
    for (final p in _db.parents.values) {
      if (p.phone == phone) return p;
    }
    return null;
  }

  ParentUser _requireUser() {
    final user = _currentUser;
    if (user == null) throw const AppException('Önce giriş yapın.');
    return user;
  }

  void _checkPassword(ParentUser user, String password) {
    if (_db.passwordsByEmail[user.email] != password) {
      throw const AppException('Mevcut şifre hatalı.');
    }
  }

  void _save(ParentUser user) {
    _db.parents[user.id] = user;
    _setUser(user);
  }

  void _setUser(ParentUser? user) {
    _currentUser = user;
    _authChanges.add(user);
  }
}
