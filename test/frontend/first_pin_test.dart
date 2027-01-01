import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/mock/mock_auth_repository.dart';
import 'package:otizm_destek/backend/mock/mock_database.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';

import 'test_app.dart';
import '../support/texts.dart';

/// Firebase gibi: oturum haberi yayınlandıktan sonra işlem biraz daha sürer.
class _SlowAuth extends MockAuthRepository {
  _SlowAuth(MockDatabase db) : super(db, () => turkish);

  @override
  Future<ParentUser> signIn({
    required String email,
    required String password,
  }) async {
    final user = await super.signIn(email: email, password: password);
    await Future<void>.delayed(const Duration(seconds: 1));
    return user;
  }
}

void main() {
  Future<void> open(WidgetTester tester) async {
    final device = TestDevice()..biometric.available = false;
    device.secrets.values.clear();
    await pumpApp(
      tester,
      device: device,
      choice: 'Ebeveyn',
      overrides: [
        authRepositoryProvider.overrideWith(
          (ref) => _SlowAuth(ref.watch(mockDatabaseProvider)),
        ),
      ],
    );
  }

  Future<void> submit(WidgetTester tester, String password) async {
    await tester.enterText(find.byType(TextField).at(0), 'demo@otizm.app');
    await tester.enterText(find.byType(TextField).at(1), password);
    await tester.tap(find.text('Giriş yap'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  testWidgets('şifresini yeni giren ebeveynden şifre bir daha istenmez', (
    tester,
  ) async {
    await open(tester);
    await submit(tester, '123456');
    expect(find.text('Hesap şifremi gir'), findsNothing);
    expect(find.text('PIN\'inizi belirleyin'), findsOneWidget);
  });

  testWidgets('yanlış şifre, PIN belirleme hakkı vermez', (tester) async {
    await open(tester);
    await submit(tester, 'yanlis1');
    expect(find.text('PIN\'inizi belirleyin'), findsNothing);
    expect(find.text('Giriş yap'), findsWidgets);
  });
}
