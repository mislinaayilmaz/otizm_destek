import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/content/video_catalog.dart';
import 'package:otizm_destek/backend/models/activity_type.dart';
import 'package:otizm_destek/frontend/app.dart';
import 'package:otizm_destek/frontend/router.dart';
import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/texts.dart';
import 'test_app.dart';

/// Türkçe harf ya da İngilizcede bulunmayan Türkçe sözcük.
final _turkishText = RegExp(
  r'[çğışöüÇĞİŞÖÜ]|\b(ve|ile|bir|Bulut|Deniz|Ebeveyn|Ayarlar|dk|sn|Ev|Okul)\b',
);

/// Ekrandaki yazılar. "Türkçe" yalnızca dil düğmesinde kendi adıyla durur.
List<String> _texts(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(find.byType(Text)))
    text.data ?? text.textSpan?.toPlainText() ?? '',
  for (final field in tester.widgetList<TextField>(find.byType(TextField)))
    '${field.decoration?.labelText} ${field.decoration?.hintText}',
].where((text) => text != 'Türkçe').toList();

void _expectEnglish(WidgetTester tester, String where) {
  for (final text in _texts(tester)) {
    expect(text, isNot(matches(_turkishText)), reason: where);
  }
}

void main() {
  const inEnglish = <String, Object>{'language': 'en'};

  testWidgets('uygulama İngilizce açılır', (tester) async {
    await pumpApp(tester, prefs: {'language': ''});
    expect(find.text(english.whoWillUse), findsOneWidget);
    expect(find.text(turkish.whoWillUse), findsNothing);
    _expectEnglish(tester, 'ilk ekran');
  });

  testWidgets('ilk ekrandan Türkçe seçilir ve kaydedilir', (tester) async {
    await pumpApp(tester, prefs: inEnglish);
    await tester.tap(find.text('Türkçe'));
    await tester.pumpAndSettle();
    expect(find.text(turkish.whoWillUse), findsOneWidget);

    final saved = await SharedPreferences.getInstance();
    expect(saved.getString('language'), 'tr');
  });

  testWidgets('Ayarlar\'dan dil değişir', (tester) async {
    final (container, _) = await pumpApp(tester, prefs: inEnglish);
    await signInAsDemoParent(tester, strings: english);
    container.read(routerProvider).go(Routes.parentSettings);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(LanguageSwitch),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Türkçe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Türkçe'));
    await tester.pumpAndSettle();
    expect(find.text(turkish.languageHint), findsOneWidget);
    expect(find.byType(OtizmDestekApp), findsOneWidget);
  });

  testWidgets('ebeveyn ekranlarında Türkçe kalmaz', (tester) async {
    final (container, _) = await pumpApp(tester, prefs: inEnglish);
    await signInAsDemoParent(tester, strings: english);
    for (final route in [
      Routes.parentHome,
      Routes.parentLocation,
      Routes.parentWalkie,
      Routes.parentSettings,
      Routes.parentProfile,
      Routes.addChild,
      Routes.childEdit('child_demo'),
      Routes.childReports('child_demo'),
      Routes.childRestrictions('child_demo'),
      Routes.childSchedule('child_demo'),
    ]) {
      container.read(routerProvider).go(route);
      await tester.pumpAndSettle();
      _expectEnglish(tester, route);
      final page = find.byType(Scrollable).first;
      for (var i = 0; i < 4; i++) {
        await tester.drag(page, const Offset(0, -500), warnIfMissed: false);
        await tester.pumpAndSettle();
        _expectEnglish(tester, '$route, aşağısı');
      }
    }
  });

  testWidgets('çocuk ekranlarında Türkçe kalmaz', (tester) async {
    final (container, device) = await pumpApp(
      tester,
      prefs: {
        ...inEnglish,
        'paired_child_id': 'child_demo',
        'shared_phone': false,
        'location_setup': 'done',
      },
      choice: english.child,
    );
    for (final route in [
      Routes.childHome,
      for (final section in ActivityType.values) Routes.childActivity(section),
      Routes.childHelp,
    ]) {
      container.read(routerProvider).go(route);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      _expectEnglish(tester, route);
    }
    for (final said in device.speech.spoken) {
      expect(said, isNot(matches(_turkishText)));
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  });

  test('İngilizce metin dosyasında Türkçe harf yok', () {
    final arb = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final entry in arb.entries) {
      expect('${entry.value}', isNot(matches(_turkishText)), reason: entry.key);
    }
  });

  test('uygulamanın adı her yerde Autism Support', () {
    final named = [
      'ios/Runner/Info.plist',
      'lib/l10n/app_en.arb',
      'lib/l10n/app_tr.arb',
      'lib/frontend/app.dart',
      'lib/frontend/screens/entry/chooser_screen.dart',
      'lib/frontend/screens/entry/login_screen.dart',
    ];
    for (final path in named) {
      final text = File(path).readAsStringSync();
      expect(text, contains('Autism Support'), reason: path);
      expect(text, isNot(contains('Otizm Destek')), reason: path);
    }
  });

  test('her videonun iki dilde de dosyası ve süresi var', () {
    for (final video in videoCatalog) {
      for (final strings in [english, turkish]) {
        expect(File(video.videoAsset(strings)).existsSync(), isTrue);
        expect(File(video.thumbnailAsset(strings)).existsSync(), isTrue);
        expect(video.duration(strings), greaterThan(Duration.zero));
      }
    }
  });
}
