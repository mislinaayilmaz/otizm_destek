import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/frontend/router.dart';
import 'package:otizm_destek/frontend/routes.dart';

import 'test_app.dart';

void main() {
  final name = find.widgetWithText(TextField, 'Adı');
  final emoji = find.widgetWithText(TextField, 'Emoji');
  final search = find.widgetWithText(TextField, 'Ara veya kendin yaz');

  bool enabled(WidgetTester tester, String label) =>
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, label))
          .onPressed !=
      null;

  ChildProfile demo(ProviderContainer container) =>
      container.read(mockDatabaseProvider).children['child_demo']!;

  Future<ProviderContainer> openForm(WidgetTester tester, String route) async {
    final (container, _) = await pumpApp(tester);
    await signInAsDemoParent(tester);
    container.read(routerProvider).push(route);
    await tester.pumpAndSettle();
    return container;
  }

  Future<void> openInterests(WidgetTester tester) async {
    await tester.ensureVisible(find.text('İlgi alanı seç'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('İlgi alanı seç'));
    await tester.pumpAndSettle();
  }

  testWidgets('yeni çocuk: ad, klavyeden resim, aranan ve yazılan ilgi alanı', (
    tester,
  ) async {
    final container = await openForm(tester, Routes.addChild);
    const save = 'Kaydet ve eşleştirme kodu al';
    expect(enabled(tester, save), isFalse, reason: 'ad yazılmadı');

    await tester.enterText(name, 'Ece 123😀');
    await tester.enterText(emoji, '🦖');
    await openInterests(tester);

    await tester.enterText(search, 'kopek');
    await tester.pumpAndSettle();
    expect(find.text('Trenler'), findsNothing);
    await tester.tap(find.text('Köpekler'));
    await tester.enterText(search, 'Asansör düğmeleri');
    await tester.pumpAndSettle();
    await tester.tap(find.text('"Asansör düğmeleri" ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tamam (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Köpekler'), findsOneWidget);
    expect(find.text('Asansör düğmeleri'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, save));
    await tester.pumpAndSettle();
    final added = container
        .read(mockDatabaseProvider)
        .children
        .values
        .singleWhere((child) => child.id != 'child_demo');
    expect(added.name, 'Ece');
    expect(added.avatar, '🦖');
    expect(added.interests, ['Köpekler', 'Asansör düğmeleri']);
    expect(find.text('Kopyala'), findsOneWidget, reason: 'eşleştirme kodu');
  });

  testWidgets('ana sayfadan profil düzenlenir, yalnızca değişince kaydedilir', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester);
    await signInAsDemoParent(tester);
    final before = demo(container);
    await tester.tap(find.byTooltip('Profili düzenle'));
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(name).controller!.text, before.name);
    expect(find.text('Trenler'), findsOneWidget);
    expect(enabled(tester, 'Kaydet'), isFalse, reason: 'değişiklik yok');

    await tester.enterText(name, 'Deniz Can');
    await tester.pump();
    expect(enabled(tester, 'Kaydet'), isTrue);
    await tester.enterText(name, before.name);
    await tester.pump();
    expect(enabled(tester, 'Kaydet'), isFalse, reason: 'eski hâline döndü');

    await tester.enterText(name, 'Deniz Can');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Profil kaydedildi'), findsOneWidget);
    expect(find.text('Deniz Can'), findsWidgets);
    expect(demo(container).name, 'Deniz Can');
    expect(demo(container).settings, before.settings);
  });

  testWidgets('kaydetmeden geri gidilirse sorulur', (tester) async {
    final container = await openForm(tester, Routes.childEdit('child_demo'));
    final before = demo(container).name;

    // Değişiklik yokken doğrudan çıkılır.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(name, findsNothing);

    container.read(routerProvider).push(Routes.childEdit('child_demo'));
    await tester.pumpAndSettle();
    await tester.enterText(name, 'Başka');
    await tester.pump();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Kaydetmeden çıkılsın mı?'), findsOneWidget);
    await tester.tap(find.text('Düzenlemeye dön'));
    await tester.pumpAndSettle();
    expect(name, findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydetmeden çık'));
    await tester.pumpAndSettle();
    expect(name, findsNothing);
    expect(demo(container).name, before);
  });

  testWidgets('Ayarlar\'da her çocuğun profili açılır', (tester) async {
    await pumpApp(tester);
    await signInAsDemoParent(tester);
    await tester.tap(find.text('Ayarlar'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Çocuklar'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Deniz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Deniz'));
    await tester.pumpAndSettle();
    expect(find.text('Çocuk profili'), findsOneWidget);
  });
}
