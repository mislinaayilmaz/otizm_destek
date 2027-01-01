import 'dart:convert';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/firebase/firestore_child_repository.dart';
import 'package:otizm_destek/backend/firebase/firestore_refs.dart';
import 'package:otizm_destek/backend/mock/mock_child_repository.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';
import 'package:otizm_destek/backend/state/mode_switcher.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';
import 'package:otizm_destek/frontend/router.dart';
import 'package:otizm_destek/frontend/routes.dart';

import 'test_app.dart';
import '../support/texts.dart';

/// Ebeveynin kapattığı bölüm, çocuk moduna her geçişte gerçekten kapalı olmalı.
void main() {
  Future<void> closeGamesAsParent(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('Kısıtlamalar'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Kısıtlamalar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kısıtlamalar'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.widgetWithText(SwitchListTile, 'Oyunlar'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.widgetWithText(SwitchListTile, 'Oyunlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Oyunlar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kaydedildi'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  }

  Future<void> playThenClose(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    // Çocuk önce oynar (ayarlar bu telefonda bir kez okunmuş olur).
    expect(find.text('Oyunlar'), findsOneWidget);
    container.read(modeSwitcherProvider).switchToParent();
    await tester.pumpAndSettle();
    await closeGamesAsParent(tester);
    await container.read(modeSwitcherProvider).switchToChild('child_demo');
    await tester.pumpAndSettle();
    expect(find.text('Videolar'), findsOneWidget);
    expect(find.text('Oyunlar'), findsNothing);
  }

  testWidgets('kapatılan Oyunlar çocuk ekranında görünmez (demo)', (
    tester,
  ) async {
    final (container, _) = await pumpApp(
      tester,
      signedIn: true,
      choice: 'Çocuk',
    );
    await playThenClose(tester, container);
  });

  testWidgets('kapatılan Oyunlar çocuk ekranında görünmez (Firestore)', (
    tester,
  ) async {
    final firestore = FakeFirebaseFirestore();
    final refs = FirestoreRefs(firestore);
    await refs
        .child('child_demo')
        .set(
          const ChildProfile(
            id: 'child_demo',
            parentIds: ['parent_demo'],
            name: 'Deniz',
            age: 6,
            avatar: '🦊',
            settings: ChildSettings(allowedFromHour: 0, allowedToHour: 24),
          ).toMap(),
        );
    final (container, _) = await pumpApp(
      tester,
      signedIn: true,
      choice: 'Çocuk',
      overrides: [
        childRepositoryProvider.overrideWithValue(
          FirestoreChildRepository(
            refs,
            () async => 'parent_demo',
            () => turkish,
          ),
        ),
      ],
    );
    await playThenClose(tester, container);
  });

  testWidgets('düğmelerle gidip gelince de kapalı kalır', (tester) async {
    final (container, _) = await pumpApp(
      tester,
      signedIn: true,
      choice: 'Çocuk',
    );
    for (var round = 0; round < 3; round++) {
      final open = round.isEven;
      expect(find.text('Oyunlar'), open ? findsOneWidget : findsNothing);
      await tester.tap(find.text('Ebeveyn'));
      await tester.pumpAndSettle();
      if (find.text('0').evaluate().isNotEmpty) await typePin(tester, testPin);
      await closeGamesAsParent(tester);
      final button = find.text('Çocuk moduna geç');
      await tester.scrollUntilVisible(
        button,
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    expect(container.read(deviceModeProvider), DeviceMode.child);
    expect(find.text('Oyunlar'), findsNothing);
  });

  group('Kısıtlamalar ekranı', () {
    Future<ProviderContainer> open(WidgetTester tester) async {
      final (container, _) = await pumpApp(
        tester,
        signedIn: true,
        choice: 'Çocuk',
      );
      container.read(modeSwitcherProvider).switchToParent();
      await tester.pumpAndSettle();
      container
          .read(routerProvider)
          .push(Routes.childRestrictions('child_demo'));
      await tester.pumpAndSettle();
      return container;
    }

    bool saveEnabled(WidgetTester tester) =>
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Kaydet'))
            .onPressed !=
        null;

    Future<void> toggle(WidgetTester tester, String section) async {
      final row = find.widgetWithText(SwitchListTile, section);
      await tester.scrollUntilVisible(
        row,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
    }

    testWidgets('Kaydet yalnızca bir şey değişince açılır', (tester) async {
      await open(tester);
      expect(saveEnabled(tester), isFalse, reason: 'hiçbir şey değişmedi');

      await toggle(tester, 'Oyunlar');
      expect(saveEnabled(tester), isTrue);

      await toggle(tester, 'Oyunlar');
      expect(saveEnabled(tester), isFalse, reason: 'eski hâline döndü');

      await toggle(tester, 'Oyunlar');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(saveEnabled(tester), isFalse, reason: 'kaydedildi');
    });

    testWidgets('her bölümün açık mı kapalı mı olduğu yazar', (tester) async {
      await open(tester);
      final row = find.widgetWithText(SwitchListTile, 'Oyunlar');
      await toggle(tester, 'Oyunlar');
      expect(
        find.descendant(of: row, matching: find.textContaining('Kapalı')),
        findsOneWidget,
      );
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.textContaining('Oyunlar'),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('ad değişmeden Kaydet kapalıdır', (tester) async {
    final (container, _) = await pumpApp(
      tester,
      signedIn: true,
      choice: 'Çocuk',
    );
    container.read(modeSwitcherProvider).switchToParent();
    await tester.pumpAndSettle();
    container.read(routerProvider).push(Routes.parentProfile);
    await tester.pumpAndSettle();
    final save = find.widgetWithText(FilledButton, 'Kaydet');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    await tester.enterText(find.byType(TextField).first, 'Yeni Ad');
    await tester.pump();
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
  });

  group('ayarlar henüz gelmediyse', () {
    testWidgets('yalnızca her zaman açık bölümler görünür', (tester) async {
      await pumpApp(
        tester,
        prefs: childsPhone,
        choice: 'Çocuk',
        overrides: [childRepositoryProvider.overrideWith(_SilentChildren.new)],
      );
      expect(find.text('Kartlar'), findsOneWidget);
      expect(find.text('Oyunlar'), findsNothing);
      expect(find.text('Videolar'), findsNothing);
    });

    testWidgets('bu telefonda son bilinen ayarlar geçerlidir', (tester) async {
      await pumpApp(
        tester,
        prefs: {
          ...childsPhone,
          'child_settings_child_demo': jsonEncode(
            ChildSettings(
              allowedFromHour: 0,
              allowedToHour: 24,
              enabledActivities: {...ActivityType.values}
                ..remove(ActivityType.games),
            ).toMap(),
          ),
        },
        choice: 'Çocuk',
        overrides: [childRepositoryProvider.overrideWith(_SilentChildren.new)],
      );
      expect(find.text('Videolar'), findsOneWidget);
      expect(find.text('Oyunlar'), findsNothing);
    });

    testWidgets('kardeşin ayarı kullanılmaz', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        signedIn: true,
        choice: 'Çocuk',
      );
      expect(find.text('Oyunlar'), findsOneWidget);
      final settings = container.listen(childSettingsProvider, (_, _) {});
      await container
          .read(pairedChildIdProvider.notifier)
          .useChildOnThisDevice('kardes');
      expect(
        settings.read().enabledActivities,
        isNot(contains(ActivityType.games)),
      );
      await tester.pumpAndSettle();
    });
  });
}

const childsPhone = {
  'paired_child_id': 'child_demo',
  'shared_phone': false,
  'location_setup': 'done',
};

/// İnternet çok yavaş: çocuk profili hiç gelmez.
class _SilentChildren extends MockChildRepository {
  _SilentChildren(Ref ref) : super(ref.watch(mockDatabaseProvider));

  @override
  Stream<ChildProfile?> watchChild(String childId) => const Stream.empty();
}
