import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../data/models/parent_user.dart';
import '../../../data/repositories/repository_providers.dart';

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

  /// Başarılıysa `null`, değilse kullanıcıya gösterilecek hata mesajı döner.
  Future<String?> signIn(String email, String password) => _run(() async {
    state = await ref
        .read(authRepositoryProvider)
        .signIn(email: email, password: password);
  });

  Future<String?> register(String name, String email, String password) =>
      _run(() async {
        state = await ref
            .read(authRepositoryProvider)
            .register(name: name, email: email, password: password);
      });

  Future<void> signOut() => ref.read(authRepositoryProvider).signOut();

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
