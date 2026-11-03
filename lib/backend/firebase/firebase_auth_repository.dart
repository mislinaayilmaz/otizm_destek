import 'package:firebase_auth/firebase_auth.dart';

import 'package:otizm_destek/backend/models/parent_user.dart';
import 'package:otizm_destek/backend/repositories/auth_repository.dart';
import 'package:otizm_destek/backend/utils/app_exception.dart';

import 'firestore_refs.dart';

/// Ebeveyn hesapları: Firebase Authentication (e-posta/şifre).
///
/// Çocuk cihazları anonim oturum kullanır (bkz. FirestoreChildRepository.pairDevice);
/// anonim kullanıcılar ebeveyn sayılmaz.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._refs);

  final FirebaseAuth _auth;
  final FirestoreRefs _refs;

  @override
  ParentUser? get currentUser => _toParent(_auth.currentUser);

  @override
  Stream<ParentUser?> authStateChanges() => _auth.userChanges().map(_toParent);

  @override
  Future<ParentUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _toParent(credential.user)!;
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e));
    }
  }

  @override
  Future<ParentUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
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
    } on FirebaseAuthException catch (e) {
      throw AppException(_message(e));
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  ParentUser? _toParent(User? user) {
    if (user == null || user.isAnonymous) return null;
    return ParentUser(
      id: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
    );
  }

  String _message(FirebaseAuthException e) => switch (e.code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'E-posta veya şifre hatalı.',
    'invalid-email' => 'Geçerli bir e-posta adresi girin.',
    'email-already-in-use' => 'Bu e-posta ile zaten bir hesap var.',
    'weak-password' => 'Şifre en az 6 karakter olmalı.',
    'network-request-failed' => 'İnternet bağlantısı yok.',
    'too-many-requests' =>
      'Çok fazla deneme yapıldı. Biraz sonra tekrar deneyin.',
    _ => 'Bir sorun oluştu (${e.code}).',
  };
}
