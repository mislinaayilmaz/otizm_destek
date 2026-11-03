import 'dart:async';

import 'package:otizm_destek/backend/models/parent_user.dart';
import 'package:otizm_destek/backend/repositories/auth_repository.dart';
import 'package:otizm_destek/backend/utils/app_exception.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

import 'mock_database.dart';

class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._db);

  final MockDatabase _db;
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
  Future<ParentUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_db.passwordsByEmail.containsKey(normalized)) {
      throw const AppException('Bu e-posta ile zaten bir hesap var.');
    }
    if (password.length < 6) {
      throw const AppException('Şifre en az 6 karakter olmalı.');
    }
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

  void _setUser(ParentUser? user) {
    _currentUser = user;
    _authChanges.add(user);
  }
}
