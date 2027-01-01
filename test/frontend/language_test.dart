import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/models/app_language.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

import 'test_app.dart';

void main() {
  Future<void> openConfirm(WidgetTester tester) async {
    final context = tester.element(find.byType(TextField).first);
    showConfirmDialog(
      context,
      title: 'Başlık',
      message: 'Mesaj',
      confirmLabel: 'Onay',
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Türkçe seçiliyken telefonun hazır metinleri de Türkçedir', (
    tester,
  ) async {
    await pumpApp(tester, choice: 'Ebeveyn');
    await openConfirm(tester);

    expect(find.text('Vazgeç'), findsOneWidget);
    final context = tester.element(find.text('Vazgeç'));
    expect(MaterialLocalizations.of(context).pasteButtonLabel, 'Yapıştır');
  });

  testWidgets('dil değişince ortak metinler hemen değişir', (tester) async {
    final (container, _) = await pumpApp(tester, choice: 'Ebeveyn');
    await container.read(languageProvider.notifier).change(AppLanguage.english);
    await tester.pumpAndSettle();
    await openConfirm(tester);

    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Vazgeç'), findsNothing);
    expect(container.read(stringsProvider).cancel, 'Cancel');
  });

  testWidgets('seçilen dil uygulama yeniden açılınca hatırlanır', (
    tester,
  ) async {
    final (container, _) = await pumpApp(tester, prefs: {'language': 'en'});
    expect(container.read(languageProvider), AppLanguage.english);
  });

  testWidgets('tanınmayan dil kaydı İngilizce sayılır', (tester) async {
    final (container, _) = await pumpApp(tester, prefs: {'language': 'xx'});
    expect(container.read(languageProvider), AppLanguage.english);
  });

  test('her metin iki dilde de var ve aynı boşlukları kullanır', () {
    Map<String, dynamic> read(String code) =>
        jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync())
            as Map<String, dynamic>;
    Map<String, Set<String>> texts(Map<String, dynamic> arb) => {
      for (final e in arb.entries)
        if (!e.key.startsWith('@'))
          e.key: {
            for (final m in RegExp(
              r'(?<!\w)\{(\w+)[,}]',
            ).allMatches('${e.value}'))
              m.group(1)!,
          },
    };
    final turkish = texts(read('tr'));
    final english = texts(read('en'));

    expect(english.keys.toSet(), turkish.keys.toSet());
    for (final key in turkish.keys) {
      expect(english[key], turkish[key], reason: key);
    }
  });
}
