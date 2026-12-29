import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/mode_switcher.dart';
import 'package:otizm_destek/frontend/router.dart';
import 'package:otizm_destek/frontend/routes.dart';

import 'test_app.dart';

void main() {
  Future<ProviderContainer> openDialog(WidgetTester tester) async {
    final (container, _) = await pumpApp(
      tester,
      signedIn: true,
      choice: 'Çocuk',
    );
    container.read(modeSwitcherProvider).switchToParent();
    await tester.pumpAndSettle();
    container.read(routerProvider).push(Routes.childSchedule('child_demo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Adım ekle'));
    await tester.pumpAndSettle();
    return container;
  }

  final title = find.widgetWithText(TextField, 'Adım (ör. Elini yıka)');
  final add = find.widgetWithText(FilledButton, 'Ekle');

  List<ScheduleItem> items(ProviderContainer c) =>
      c.read(mockDatabaseProvider).schedules['child_demo']!;

  testWidgets('adım adı yazılmadan Ekle kapalıdır', (tester) async {
    await openDialog(tester);
    expect(tester.widget<FilledButton>(add).onPressed, isNull);
    await tester.enterText(title, 'Diş fırçala');
    await tester.pump();
    expect(tester.widget<FilledButton>(add).onPressed, isNotNull);
  });

  testWidgets('saat yazılmaz, tekerlekten seçilir ve kaldırılabilir', (
    tester,
  ) async {
    final container = await openDialog(tester);
    expect(find.byType(TextField), findsNWidgets(2), reason: 'ad ve emoji');
    await tester.enterText(title, 'Kahvaltı');
    await tester.tap(find.text('Saat seç'));
    await tester.pumpAndSettle();

    final wheel = tester.widget<CupertinoDatePicker>(
      find.byType(CupertinoDatePicker),
    );
    expect(wheel.mode, CupertinoDatePickerMode.time);
    expect(wheel.use24hFormat, isTrue);
    wheel.onDateTimeChanged(DateTime(2026, 1, 1, 8, 5));
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(find.text('08:05'), findsOneWidget);

    await tester.tap(find.byTooltip('Saati kaldır'));
    await tester.pumpAndSettle();
    expect(find.text('08:05'), findsNothing);

    await tester.tap(find.text('Saat seç'));
    await tester.pumpAndSettle();
    tester
        .widget<CupertinoDatePicker>(find.byType(CupertinoDatePicker))
        .onDateTimeChanged(DateTime(2026, 1, 1, 18, 30));
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(items(container).last.timeLabel, '18:30');
  });

  testWidgets('emoji klavyeden de yazılır; harf kabul edilmez', (tester) async {
    final container = await openDialog(tester);
    await tester.enterText(title, 'Yüzme');
    final emoji = find.widgetWithText(TextField, 'Emoji');
    await tester.enterText(emoji, 'a');
    await tester.pump();
    expect(tester.widget<TextField>(emoji).controller!.text, isNot('a'));

    await tester.enterText(emoji, '🏊');
    await tester.pump();
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(items(container).last.emoji, '🏊');
  });

  testWidgets('hazır resimler de seçilebilir', (tester) async {
    final container = await openDialog(tester);
    await tester.enterText(title, 'Uyku');
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, '🌙'));
    await tester.tap(find.widgetWithText(ChoiceChip, '🌙'));
    await tester.pump();
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(items(container).last.emoji, '🌙');
  });
}
