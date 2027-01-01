import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/frontend/router.dart';
import 'package:otizm_destek/frontend/routes.dart';

import 'test_app.dart';
import '../support/texts.dart';

const _childPrefs = {
  'paired_child_id': 'child_demo',
  'shared_phone': false,
  'location_setup': 'done',
};

/// Çocuğun günlük süresi dolmuş: her bölümde mola ekranı çıkar.
Future<void> _useUpTime(ProviderContainer container) async {
  await container
      .read(childRepositoryProvider)
      .updateSettings(
        'child_demo',
        const ChildSettings(
          allowedFromHour: 0,
          allowedToHour: 24,
          dailyLimitMinutes: 15,
        ),
      );
  await container
      .read(localStorageProvider)
      .setUsedMinutesOn('child_demo', DateTime.now(), 15);
}

/// Adrese gider; Sakinleş gibi sürekli hareket eden ekranlarda
/// `pumpAndSettle` bitmediği için sabit süre ilerletilir.
Future<void> _goTo(
  WidgetTester tester,
  ProviderContainer container,
  String location,
) async {
  container.read(routerProvider).go(location);
  await _advance(tester);
}

Future<void> _advance(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

/// Ekranın zamanlayıcıları (nefes, sesli yönerge) test bitmeden kapansın.
Future<void> _closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 30));
}

List<EmergencyAlert> _calls(ProviderContainer container) =>
    container.read(mockDatabaseProvider).alerts['child_demo'] ?? const [];

Future<void> _parentAnswers(ProviderContainer container) => container
    .read(communicationRepositoryProvider)
    .updateAlertStatus(
      'child_demo',
      _calls(container).last.id,
      AlertStatus.acknowledged,
    );

/// Aynı telefonda mod değişmiş gibi: çağrılar ekran açılırken zaten bellekte.
Future<void> _keepCallsLoaded(
  WidgetTester tester,
  ProviderContainer container,
) async {
  container.listen(openAlertsProvider('child_demo'), (_, _) {});
  await tester.pumpAndSettle();
}

void main() {
  group('mola ekranı yardım yolunu kapatmaz', () {
    for (final section in [
      ActivityType.schedule,
      ActivityType.communication,
      ActivityType.walkie,
      ActivityType.calm,
    ]) {
      testWidgets('süre dolunca da ${section.label(turkish)} açılır', (
        tester,
      ) async {
        final (container, _) = await pumpApp(
          tester,
          prefs: _childPrefs,
          choice: 'Çocuk',
        );
        await _useUpTime(container);
        await _goTo(tester, container, Routes.childActivity(section));
        final onBreak = find.text('Mola zamanı').evaluate().isNotEmpty;
        await _closeApp(tester);
        expect(onBreak, isFalse);
      });
    }

    testWidgets('süre dolunca oyunlar ve videolar kapalı kalır', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      await _useUpTime(container);
      for (final section in [
        ActivityType.games,
        ActivityType.videos,
        ActivityType.companion,
      ]) {
        await _goTo(tester, container, Routes.childActivity(section));
        expect(find.text('Mola zamanı'), findsOneWidget, reason: section.name);
      }
    });

    testWidgets('mola ekranından açık bölümlere dokunarak girilir', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      await _useUpTime(container);
      await _goTo(tester, container, Routes.childActivity(ActivityType.games));

      for (final label in ['Günüm', 'Kartlar', 'Telsiz', 'Sakinleş']) {
        expect(find.text(label), findsOneWidget);
      }
      await tester.tap(find.text('Kartlar'));
      await tester.pumpAndSettle();
      expect(find.text('Mola zamanı'), findsNothing);
    });

    testWidgets('açık bölümden geri dönünce yine mola ekranı gelir', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      await _useUpTime(container);
      await _goTo(tester, container, Routes.childActivity(ActivityType.games));
      await tester.tap(find.text('Kartlar'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
      await tester.pumpAndSettle();

      expect(find.text('Mola zamanı'), findsOneWidget);
      expect(find.text('Bugün nasıl hissediyorsun?'), findsNothing);
    });

    testWidgets('ebeveynin kapattığı bölüm mola ekranında görünmez', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      await container
          .read(childRepositoryProvider)
          .updateSettings(
            'child_demo',
            ChildSettings(
              allowedFromHour: 0,
              allowedToHour: 24,
              dailyLimitMinutes: 15,
              enabledActivities: {...ActivityType.values}
                ..remove(ActivityType.walkie),
            ),
          );
      await container
          .read(localStorageProvider)
          .setUsedMinutesOn('child_demo', DateTime.now(), 15);
      await _goTo(tester, container, Routes.childActivity(ActivityType.games));

      expect(find.text('Kartlar'), findsOneWidget);
      expect(find.text('Telsiz'), findsNothing);
    });
  });

  testWidgets('mola ekranı küçük ekranda ve büyük yazıda taşmaz', (
    tester,
  ) async {
    final (container, _) = await pumpApp(
      tester,
      prefs: _childPrefs,
      choice: 'Çocuk',
    );
    await _useUpTime(container);
    tester.view.physicalSize = const Size(375 * 3, 667 * 3);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _goTo(tester, container, Routes.childActivity(ActivityType.games));
    expect(find.text('Mola zamanı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('aynı yardım çağrısı sürer', () {
    testWidgets('Yardım ekranına dönünce ikinci alarm gitmez', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      await _goTo(tester, container, Routes.childHelp);
      await _goTo(tester, container, Routes.childHome);
      await _goTo(tester, container, Routes.childHelp);

      expect(_calls(container), hasLength(1));
      expect(find.text('Ailene haber verdim.'), findsOneWidget);
    });

    testWidgets('5 dakikadır cevap yoksa Yardım yeniden haber verir', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      container.read(mockDatabaseProvider).alerts['child_demo'] = [
        EmergencyAlert(
          id: 'eski',
          childId: 'child_demo',
          status: AlertStatus.active,
          createdAt: DateTime.now().subtract(const Duration(minutes: 6)),
        ),
      ];
      container.read(mockDatabaseProvider).notifyChanged();
      await tester.pumpAndSettle();
      await _goTo(tester, container, Routes.childHelp);

      expect(_calls(container), hasLength(2));
    });

    testWidgets('Yardım\'a basıp hemen geri dönünce de çağrı gider', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      container.read(routerProvider).go(Routes.childHelp);
      await tester.pump();
      await _goTo(tester, container, Routes.childHome);

      expect(_calls(container), hasLength(1));
      expect(tester.takeException(), isNull);
    });
  });

  group('"Ailen geliyor" haberi', () {
    testWidgets('nefes ekranında görünür ve bir kez söylenir', (tester) async {
      final (container, device) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      await _goTo(tester, container, Routes.childHelp);
      await _goTo(tester, container, Routes.childActivity(ActivityType.calm));
      await _parentAnswers(container);
      await _advance(tester);
      // Şerit; Bulut da aynı haberi kendi sözüyle verir.
      final visible = find.text('Ailen geliyor').evaluate().length;

      await _goTo(tester, container, Routes.childHome);
      await _goTo(tester, container, Routes.childHelp);
      final said = device.speech.spoken
          .where((s) => s.contains('Ailen geliyor'))
          .length;
      await _closeApp(tester);

      expect(visible, 1);
      expect(said, 1);
    });

    testWidgets('her çocuk ekranında görünür, geri düğmesini örtmez', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      await _goTo(tester, container, Routes.childHelp);
      await _parentAnswers(container);
      for (final section in ActivityType.values) {
        await _goTo(tester, container, Routes.childActivity(section));
        final banner = find.textContaining('Ailen geliyor');
        expect(banner, findsOneWidget, reason: section.label(turkish));
        final back = find.byIcon(Icons.arrow_back_rounded).first;
        expect(
          tester.getRect(banner).bottom,
          lessThan(tester.getRect(back).top),
          reason: section.label(turkish),
        );
        expect(tester.takeException(), isNull, reason: section.label(turkish));
      }
      await _closeApp(tester);
    });

    testWidgets('telsizdeyken yalnızca yazıyla görünür', (tester) async {
      final (container, device) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      await _goTo(tester, container, Routes.childHelp);
      await _goTo(tester, container, Routes.childActivity(ActivityType.walkie));
      await _parentAnswers(container);
      await _advance(tester);
      expect(find.text('Ailen geliyor'), findsOneWidget);
      expect(
        device.speech.spoken.where((s) => s.contains('Ailen geliyor')),
        isEmpty,
        reason: 'canlı konuşmaya karışmasın',
      );
    });

    testWidgets('telsizden geri dönünce "Ailen telsizde" şeridi görünür', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      final parent = container
          .read(walkieServiceProvider)
          .open('child_demo', WalkieRole.parent);
      await parent.join();
      await _goTo(tester, container, Routes.childActivity(ActivityType.walkie));
      expect(find.textContaining('Ailen telsizde'), findsNothing);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
      await _advance(tester);
      final visible = find.textContaining('Ailen telsizde').evaluate().length;
      await parent.leave();
      await _closeApp(tester);
      expect(visible, 1);
    });

    testWidgets('ebeveyn çağrıyı kapatınca şerit kaybolur', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: _childPrefs,
        choice: 'Çocuk',
      );
      await _goTo(tester, container, Routes.childHelp);
      await _parentAnswers(container);
      await _goTo(tester, container, Routes.childHome);
      expect(find.textContaining('Ailen geliyor'), findsOneWidget);

      await container
          .read(communicationRepositoryProvider)
          .updateAlertStatus(
            'child_demo',
            _calls(container).last.id,
            AlertStatus.cancelled,
          );
      await _advance(tester);
      expect(find.textContaining('Ailen geliyor'), findsNothing);
    });
  });

  testWidgets('ebeveyn girmeden önce gelmiş çağrı girince hemen çıkar', (
    tester,
  ) async {
    final (container, device) = await pumpApp(tester);
    await container
        .read(communicationRepositoryProvider)
        .raiseAlert('child_demo');
    await _keepCallsLoaded(tester, container);
    await signInAsDemoParent(tester);

    expect(find.text('Gördüm, geliyorum'), findsOneWidget);
    expect(device.notifier.shown.single, contains('yardım istiyor'));
  });

  testWidgets('"Ailen geliyor" çocuk ekranı sonradan açılınca da söylenir', (
    tester,
  ) async {
    final (container, device) = await pumpApp(tester, prefs: _childPrefs);
    final calls = container.read(communicationRepositoryProvider);
    final alert = await calls.raiseAlert('child_demo');
    await calls.updateAlertStatus(
      'child_demo',
      alert.id,
      AlertStatus.acknowledged,
    );
    await _keepCallsLoaded(tester, container);
    await choose(tester, 'Çocuk');
    await _advance(tester);

    expect(find.textContaining('Ailen geliyor'), findsOneWidget);
    expect(device.speech.spoken, contains(contains('Ailen geliyor')));
    await _closeApp(tester);
  });

  group('çocuk "Yanlışlıkla bastım" deyince', () {
    testWidgets('ebeveynin uyarısı kapanır ve yanlışlıkla bastığı yazar', (
      tester,
    ) async {
      final (container, device) = await pumpApp(tester);
      await signInAsDemoParent(tester);
      final calls = container.read(communicationRepositoryProvider);
      final alert = await calls.raiseAlert('child_demo');
      await tester.pumpAndSettle();
      expect(find.text('Gördüm, geliyorum'), findsOneWidget);

      await calls.updateAlertStatus(
        'child_demo',
        alert.id,
        AlertStatus.cancelled,
      );
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('yanlışlıkla bastı'), findsOneWidget);
      expect(device.notifier.shown.last, contains('yanlışlıkla bastı'));
    });

    testWidgets('ebeveynin kendi kapattığı çağrı için bu yazı çıkmaz', (
      tester,
    ) async {
      final (container, device) = await pumpApp(tester);
      await signInAsDemoParent(tester);
      await container
          .read(communicationRepositoryProvider)
          .raiseAlert('child_demo');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gördüm, geliyorum'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Çocuk moduna geç'), findsOneWidget);

      await tester.tap(find.text('Kapat'));
      await tester.pumpAndSettle();
      expect(find.textContaining('yanlışlıkla bastı'), findsNothing);
      expect(device.notifier.shown, hasLength(1));
    });

    testWidgets('uyarıdaki "Telsizle konuş" telsizi açar', (tester) async {
      final (container, _) = await pumpApp(tester);
      await signInAsDemoParent(tester);
      await container
          .read(communicationRepositoryProvider)
          .raiseAlert('child_demo');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Telsizle konuş'));
      await _advance(tester);

      expect(find.byType(AlertDialog), findsNothing);
      expect(_calls(container).single.status, AlertStatus.acknowledged);
      expect(
        container.read(routerProvider).state.matchedLocation,
        Routes.parentWalkie,
      );
      await _closeApp(tester);
    });

    testWidgets('üst üste iki çağrıya tek cevap yeter', (tester) async {
      final (container, _) = await pumpApp(tester);
      await signInAsDemoParent(tester);
      final calls = container.read(communicationRepositoryProvider);
      await calls.raiseAlert('child_demo');
      await calls.raiseAlert('child_demo');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Gördüm, geliyorum').last);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      await tester.tap(find.text('Kapat'));
      await tester.pumpAndSettle();
      expect(find.text('Kapat'), findsNothing);
    });
  });
}
