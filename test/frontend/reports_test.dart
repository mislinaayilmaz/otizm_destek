import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/logic/games/choice_games.dart';
import 'package:otizm_destek/backend/logic/games/game_kind.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/mode_switcher.dart';
import 'package:otizm_destek/frontend/router.dart';
import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';

import 'test_app.dart';

/// Oyun kaydı: hangi oyun, ne zaman, neyi yanlış yaptı.
void main() {
  List<ActivitySession> sessions(ProviderContainer c) =>
      c.read(mockDatabaseProvider).sessions['child_demo']!;

  Future<ProviderContainer> openGame(WidgetTester tester, GameKind kind) async {
    final (container, _) = await pumpApp(
      tester,
      signedIn: true,
      choice: 'Çocuk',
    );
    container.read(mockDatabaseProvider).sessions['child_demo'] = [];
    container.read(routerProvider).go(Routes.game(kind));
    await tester.pumpAndSettle();
    return container;
  }

  SessionTracker tracker(WidgetTester tester) =>
      ActivityScope.trackerOf(tester.element(find.byType(GridView).first))!;

  testWidgets('yanlış cevap, sorusuyla birlikte kaydedilir', (tester) async {
    final container = await openGame(tester, GameKind.counting);
    // Doğru sayı, ekrandaki nesne sayısıdır; ondan farklı bir kart seçilir.
    final question = tester
        .widget<Text>(find.textContaining('Kaç tane').first)
        .data!;
    final object = CountingGame.objects.entries
        .firstWhere((o) => question.contains(o.value))
        .key;
    final answer = '${find.text(object).evaluate().length}';
    final wrongCard = tester
        .widgetList<BigCardButton>(find.byType(BigCardButton))
        .firstWhere((card) => card.emoji != answer);
    wrongCard.onTap!();
    await tester.pump();
    container.read(routerProvider).go(Routes.childHome);
    await tester.pumpAndSettle(const Duration(seconds: 1));

    final session = sessions(container).last;
    expect(session.item, GameKind.counting.name);
    expect((session.correct, session.wrong), (0, 1));
    expect(session.completed, 0);
    expect(session.mistakes.single.question, question);
    expect(session.mistakes.single.picked, wrongCard.emoji);
    expect(session.mistakes.single.expected, answer);
  });

  testWidgets('Hafızada eşi olmayan kart açmak yanlış sayılmaz', (
    tester,
  ) async {
    final container = await openGame(tester, GameKind.memory);
    final cards = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(InkWell),
    );
    // Kartlar sırayla ikişer açılır; bazıları eş çıkmaz.
    for (var i = 0; i + 1 < cards.evaluate().length; i += 2) {
      await tester.tap(cards.at(i));
      await tester.pump();
      await tester.tap(cards.at(i + 1));
      await tester.pump(const Duration(milliseconds: 1200));
    }
    final tries = tracker(tester).tries;
    expect(tries, greaterThan(0));
    container.read(routerProvider).go(Routes.childHome);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    final session = sessions(container).last;
    expect(session.wrong, 0);
    expect(session.tries, tries);
  });

  testWidgets('uygulamadan çıkınca oyun da biter, dönünce yeni kayıt başlar', (
    tester,
  ) async {
    final container = await openGame(tester, GameKind.match);
    (find.byType(BigCardButton).evaluate().first.widget as BigCardButton)
        .onTap!();
    await tester.pump(const Duration(seconds: 3));
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(sessions(container), hasLength(1));
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(tracker(tester).correct + tracker(tester).wrong, 0);
  });

  testWidgets('rapor oyunu, saatini ve yanlışını gösterir', (tester) async {
    final (container, _) = await pumpApp(
      tester,
      signedIn: true,
      choice: 'Çocuk',
    );
    final start = DateTime.now().subtract(const Duration(minutes: 1));
    container.read(mockDatabaseProvider).sessions['child_demo'] = [
      ActivitySession(
        id: 's1',
        childId: 'child_demo',
        activity: ActivityType.games,
        item: GameKind.colors.name,
        startedAt: start,
        endedAt: start.add(const Duration(seconds: 40)),
        correct: 5,
        wrong: 1,
        completed: 1,
        mistakes: const [
          Mistake(
            question: 'Kırmızı olanı bul',
            picked: 'Mavi',
            expected: 'Kırmızı',
          ),
        ],
      ),
    ];
    container.read(modeSwitcherProvider).switchToParent();
    await tester.pumpAndSettle();
    container.read(routerProvider).push(Routes.childReports('child_demo'));
    await tester.pumpAndSettle();

    final row = find.byKey(const ValueKey('oturum-s1'));
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: row, matching: find.textContaining('40 sn')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.textContaining('1 yanlış')),
      findsOneWidget,
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: row, matching: find.text('Renkler')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: row, matching: find.textContaining('Mavi')),
      findsOneWidget,
    );
  });
}
