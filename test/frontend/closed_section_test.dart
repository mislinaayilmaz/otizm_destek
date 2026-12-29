import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/content/video_catalog.dart';
import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';
import 'package:otizm_destek/frontend/router.dart';
import 'package:otizm_destek/frontend/routes.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'test_app.dart';

const childDevice = {
  'paired_child_id': 'child_demo',
  'shared_phone': false,
  'location_setup': 'done',
};

/// Videoyu gerçekten açmadan ses düzeyini ve oynatmayı kaydeder.
class _FakeVideoPlatform extends VideoPlayerPlatform {
  final volumes = <double>[];
  int played = 0;

  @override
  Future<void> init() async {}
  @override
  Future<void> dispose(int playerId) async {}
  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async => 1;
  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 30),
      size: const Size(1280, 720),
    ),
  );
  @override
  Future<void> setLooping(int playerId, bool looping) async {}
  @override
  Future<void> setVolume(int playerId, double volume) async =>
      volumes.add(volume);
  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}
  @override
  Future<void> play(int playerId) async => played++;
  @override
  Future<void> pause(int playerId) async {}
  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;
  @override
  Widget buildViewWithOptions(VideoViewOptions options) => const SizedBox();
}

void main() {
  Future<void> setUpChild(
    WidgetTester tester,
    ProviderContainer container, {
    Set<ActivityType> closed = const {},
    bool sound = true,
    int? limit,
  }) async {
    await container
        .read(childRepositoryProvider)
        .updateSettings(
          'child_demo',
          ChildSettings(
            allowedFromHour: 0,
            allowedToHour: 24,
            soundEnabled: sound,
            dailyLimitMinutes: limit,
            enabledActivities: {...ActivityType.homeTiles}..removeAll(closed),
          ),
        );
    await tester.pumpAndSettle();
  }

  group('kapatılan bölüm', () {
    testWidgets('adresle bile açılmaz, çocuk ana sayfaya dönebilir', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: childDevice,
        choice: 'Çocuk',
      );
      await setUpChild(tester, container, closed: {ActivityType.games});
      container
          .read(routerProvider)
          .go(Routes.childActivity(ActivityType.games));
      await tester.pumpAndSettle();
      expect(find.text('Aynısını Bul'), findsNothing);
      expect(find.text('Bu bölüm şu an kapalı'), findsOneWidget);
      expect(find.text('Yardım'), findsOneWidget);

      await tester.tap(find.text('Ana sayfa'));
      await tester.pumpAndSettle();
      expect(find.text('Bugün nasıl hissediyorsun?'), findsOneWidget);
    });

    testWidgets('Bulut kapalı bölümü önermez', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: childDevice,
        choice: 'Çocuk',
      );
      await setUpChild(
        tester,
        container,
        closed: {ActivityType.games, ActivityType.videos},
      );
      await tester.tap(find.text('Yorgun'));
      await tester.pumpAndSettle();
      expect(find.textContaining('dinlenelim'), findsWidgets);
      expect(find.textContaining('video'), findsNothing);
      expect(find.textContaining('Video'), findsNothing);
    });

    testWidgets(
      'Konuşalım kapalıyken duygu seçmek sohbeti açmaz ama kaydeder',
      (tester) async {
        final (container, _) = await pumpApp(
          tester,
          prefs: childDevice,
          choice: 'Çocuk',
        );
        await setUpChild(tester, container, closed: {ActivityType.companion});
        final before =
            container
                .read(mockDatabaseProvider)
                .emotions['child_demo']
                ?.length ??
            0;
        await tester.tap(find.text('Üzgün'));
        await tester.pumpAndSettle();
        // Ana ekranda kalır; ne olduğunu söyler, kendiliğinden değişmez.
        expect(find.text('Bu bölüm şu an kapalı'), findsNothing);
        expect(
          find.text('Ailen nasıl hissettiğini görebilir.'),
          findsOneWidget,
        );
        // Aynı duyguya yeniden dokunmak ikinci kayıt oluşturmaz.
        await tester.tap(find.text('Üzgün'));
        await tester.pumpAndSettle();
        expect(
          container.read(mockDatabaseProvider).emotions['child_demo']!.length,
          before + 1,
        );
      },
    );

    testWidgets('Telsiz kapalı olsa da aileye ulaşma yolu açık kalır', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: childDevice,
        choice: 'Çocuk',
      );
      await setUpChild(tester, container, closed: {ActivityType.walkie});
      expect(find.textContaining('Telsiz'), findsNothing);
      // Yardım ekranındaki "Ailemle konuş" ve aile çağırınca çıkan şerit
      // bu adrese gider.
      container
          .read(routerProvider)
          .go(Routes.childActivity(ActivityType.walkie));
      await tester.pumpAndSettle();
      expect(find.text('Bu bölüm şu an kapalı'), findsNothing);
      expect(find.textContaining('Telsiz'), findsOneWidget);
    });
  });

  group('süre', () {
    testWidgets('kardeşlerin süresi ayrı sayılır', (tester) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: childDevice,
        choice: 'Çocuk',
      );
      final repo = container.read(childRepositoryProvider);
      final sibling = await repo.addChild(
        parentId: 'parent_demo',
        name: 'Kardeş',
        age: 6,
        avatar: '🐻',
      );
      await repo.updateSettings(
        sibling.id,
        const ChildSettings(
          allowedFromHour: 0,
          allowedToHour: 24,
          dailyLimitMinutes: 30,
        ),
      );
      await container
          .read(localStorageProvider)
          .setUsedMinutesOn('child_demo', DateTime.now(), 40);
      await container
          .read(pairedChildIdProvider.notifier)
          .useChildOnThisDevice(sibling.id);
      await tester.pumpAndSettle();
      expect(find.text('Mola zamanı'), findsNothing);
    });

    testWidgets('yalnızca oyun, video ve sohbet süresi sayılır', (
      tester,
    ) async {
      final (container, _) = await pumpApp(
        tester,
        prefs: childDevice,
        choice: 'Çocuk',
      );
      final storage = container.read(localStorageProvider);
      int used() => storage.usedMinutesOn('child_demo', DateTime.now());

      await tester.pump(const Duration(minutes: 3));
      expect(used(), 0, reason: 'ana ekran');
      for (final route in [
        Routes.childHelp,
        Routes.childActivity(ActivityType.schedule),
        Routes.childActivity(ActivityType.communication),
        Routes.childActivity(ActivityType.calm),
      ]) {
        container.read(routerProvider).go(route);
        await tester.pump(const Duration(minutes: 2));
        expect(used(), 0, reason: route);
      }
      container
          .read(routerProvider)
          .go(Routes.childActivity(ActivityType.games));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(minutes: 2));
      expect(used(), 2);
    });
  });

  group('"Sesler" kapalıyken', () {
    testWidgets('Bulut ve yönergeler susar', (tester) async {
      final (container, device) = await pumpApp(
        tester,
        prefs: childDevice,
        choice: 'Çocuk',
      );
      await setUpChild(tester, container, sound: false);
      await tester.tap(find.text('Mutlu'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Merhaba Deniz'), findsWidgets);
      expect(device.speech.spoken, isEmpty);
    });

    testWidgets('video sessiz oynar', (tester) async {
      final player = _FakeVideoPlatform();
      VideoPlayerPlatform.instance = player;
      final (container, _) = await pumpApp(
        tester,
        prefs: childDevice,
        choice: 'Çocuk',
      );
      final route = Routes.video(videoCatalog.first.id);

      container.read(routerProvider).go(route);
      await tester.pumpAndSettle();
      expect(player.volumes.last, 1);

      container.read(routerProvider).go(Routes.childHome);
      await tester.pumpAndSettle();
      await setUpChild(tester, container, sound: false);
      container.read(routerProvider).go(route);
      await tester.pumpAndSettle();
      expect(player.volumes.last, 0);
      expect(player.played, 2);
    });

    testWidgets('Kartlar konuşmaya devam eder: çocuğun kendi sesidir', (
      tester,
    ) async {
      final (container, device) = await pumpApp(
        tester,
        prefs: childDevice,
        choice: 'Çocuk',
      );
      await setUpChild(tester, container, sound: false);
      container
          .read(routerProvider)
          .go(Routes.childActivity(ActivityType.communication));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Su'));
      await tester.pumpAndSettle();
      expect(device.speech.spoken, ['Su']);
    });
  });
}
