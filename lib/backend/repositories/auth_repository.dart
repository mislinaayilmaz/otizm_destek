import 'package:otizm_destek/backend/models/parent_user.dart';

/// Ebeveyn hesabı işlemleri.
///
/// Hatalar `AppException` olarak fırlatılır.
abstract class AuthRepository {
  ParentUser? get currentUser;

  Stream<ParentUser?> authStateChanges();

  Future<ParentUser> signIn({required String email, required String password});

  Future<ParentUser> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();
}
