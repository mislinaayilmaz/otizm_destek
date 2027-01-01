import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/logic/games/game_kind.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';
import 'package:otizm_destek/backend/state/location_setup_controller.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';
import 'package:otizm_destek/backend/state/parent_lock_controller.dart';

import 'routes.dart';

import 'package:otizm_destek/frontend/screens/entry/chooser_screen.dart';
import 'package:otizm_destek/frontend/screens/entry/login_screen.dart';
import 'package:otizm_destek/frontend/screens/entry/register_screen.dart';
import 'package:otizm_destek/frontend/screens/child/calm/calm_corner_screen.dart';
import 'package:otizm_destek/frontend/screens/child/communication_board_screen.dart';
import 'package:otizm_destek/frontend/screens/child/visual_schedule_screen.dart';
import 'package:otizm_destek/frontend/screens/child/child_home_screen.dart';
import 'package:otizm_destek/frontend/screens/child/companion/companion_screen.dart';
import 'package:otizm_destek/frontend/screens/child/games/game_screen.dart';
import 'package:otizm_destek/frontend/screens/child/games/games_hub_screen.dart';
import 'package:otizm_destek/frontend/screens/child/help_screen.dart';
import 'package:otizm_destek/frontend/screens/child/location_setup_screen.dart';
import 'package:otizm_destek/frontend/screens/child/child_shell.dart';
import 'package:otizm_destek/frontend/screens/child/video_player_screen.dart';
import 'package:otizm_destek/frontend/screens/child/videos_screen.dart';
import 'package:otizm_destek/frontend/screens/child/child_walkie_screen.dart';
import 'package:otizm_destek/frontend/screens/entry/pairing_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/child_form/child_form_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/location/directions_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/location/location_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/location/place_editor_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/home/parent_home_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/parent_lock_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/settings/parent_settings_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/parent_shell.dart';
import 'package:otizm_destek/frontend/screens/parent/parent_walkie_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/settings/profile_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/reports/reports_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/restrictions_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/schedule_editor_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Mod, oturum, kilit veya eşleşme değişince yönlendirme kuralları yeniden çalışır.
  final refresh = ValueNotifier(0);
  ref.listen(deviceModeProvider, (_, _) => refresh.value++);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.listen(parentUnlockedProvider, (_, _) => refresh.value++);
  ref.listen(pairedChildIdProvider, (_, _) => refresh.value++);
  ref.listen(locationSetupNeededProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: Routes.welcome,
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(
      location: state.matchedLocation,
      mode: ref.read(deviceModeProvider),
      isSignedIn: ref.read(authControllerProvider) != null,
      isUnlocked: ref.read(parentUnlockedProvider),
      isPaired: ref.read(pairedChildIdProvider) != null,
      needsLocationSetup: ref.read(locationSetupNeededProvider),
    ),
    routes: [
      GoRoute(path: Routes.welcome, builder: (_, _) => const ChooserScreen()),

      // --- Ebeveyn ---
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: Routes.parentLock,
        builder: (_, _) => const ParentLockScreen(),
      ),
      ShellRoute(
        // Alt menülü sekmeler; sekme değiştirirken geçiş animasyonu yok.
        builder: (_, state, child) =>
            ParentShell(location: state.matchedLocation, child: child),
        routes: [
          _tab(Routes.parentHome, const ParentHomeScreen()),
          _tab(Routes.parentLocation, const LocationScreen()),
          _tab(Routes.parentWalkie, const ParentWalkieScreen()),
          _tab(Routes.parentSettings, const ParentSettingsScreen()),
        ],
      ),
      // Sekmelerin üstüne tam ekran açılanlar.
      GoRoute(
        path: Routes.addChild,
        builder: (_, _) => const ChildFormScreen(),
      ),
      GoRoute(
        path: '/parent/child/:childId/edit',
        builder: (_, state) => ChildFormScreen(childId: _childId(state)),
      ),
      GoRoute(
        path: Routes.parentProfile,
        builder: (_, _) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/parent/child/:childId/restrictions',
        builder: (_, state) => RestrictionsScreen(childId: _childId(state)),
      ),
      GoRoute(
        path: '/parent/child/:childId/schedule',
        builder: (_, state) => ScheduleEditorScreen(childId: _childId(state)),
      ),
      GoRoute(
        path: '/parent/child/:childId/reports',
        builder: (_, state) => ReportsScreen(childId: _childId(state)),
      ),
      GoRoute(
        path: '/parent/child/:childId/directions',
        builder: (_, state) => DirectionsScreen(childId: _childId(state)),
      ),
      GoRoute(
        path: '/parent/child/:childId/place',
        builder: (_, state) => PlaceEditorScreen(
          childId: _childId(state),
          placeId: state.uri.queryParameters['id'],
        ),
      ),

      // --- Çocuk ---
      GoRoute(path: Routes.pair, builder: (_, _) => const PairingScreen()),
      ShellRoute(
        // Tüm çocuk ekranları ortak kabuğun içinde açılır: çocuk teması,
        // ekran süresi, konum, aile haberleri, alttaki Yardım çubuğu.
        // Adres `uri`den alınır: `matchedLocation` geri dönüşte (pop) eski
        // sayfada kalıyor ve mola ekranı ile şeritler yanlış karar veriyordu.
        builder: (_, state, child) =>
            ChildShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: Routes.childHome,
            builder: (_, _) => const ChildHomeScreen(),
            routes: [
              GoRoute(path: 'help', builder: (_, _) => const HelpScreen()),
              GoRoute(
                path: 'setup/location',
                builder: (_, _) => const LocationSetupScreen(),
              ),
              GoRoute(
                path: ActivityType.companion.name,
                builder: (_, state) => CompanionScreen(
                  mood: Emotion.values
                      .asNameMap()[state.uri.queryParameters['mood']],
                ),
              ),
              GoRoute(
                path: ActivityType.games.name,
                builder: (_, _) => const GamesHubScreen(),
                routes: [
                  GoRoute(
                    path: ':kind',
                    builder: (_, state) => GameScreen(
                      kind:
                          GameKind.tryParse(state.pathParameters['kind']) ??
                          GameKind.match,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: ActivityType.videos.name,
                builder: (_, _) => const VideosScreen(),
                routes: [
                  GoRoute(
                    path: ':videoId',
                    builder: (_, state) => VideoPlayerScreen(
                      videoId: state.pathParameters['videoId']!,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: ActivityType.schedule.name,
                builder: (_, _) => const VisualScheduleScreen(),
              ),
              GoRoute(
                path: ActivityType.communication.name,
                builder: (_, _) => const CommunicationBoardScreen(),
              ),
              GoRoute(
                path: ActivityType.walkie.name,
                builder: (_, _) => const ChildWalkieScreen(),
              ),
              GoRoute(
                path: ActivityType.calm.name,
                builder: (_, _) => const CalmCornerScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

GoRoute _tab(String path, Widget screen) => GoRoute(
  path: path,
  pageBuilder: (_, state) =>
      NoTransitionPage(key: state.pageKey, child: screen),
);

/// Seçime (çocuk / ebeveyn) göre kullanıcının bulunabileceği yerleri belirler.
String? _redirect({
  required String location,
  required DeviceMode mode,
  required bool isSignedIn,
  required bool isUnlocked,
  required bool isPaired,
  required bool needsLocationSetup,
}) {
  switch (mode) {
    case DeviceMode.choosing:
      return location == Routes.welcome ? null : Routes.welcome;

    case DeviceMode.parent:
      if (!isSignedIn || !isUnlocked) {
        // Oturum açıkken de giriş ekranında kalınabilir: PIN'i ve Face ID'si
        // olmayan ebeveyn, oturumu kapanmadan yeniden giriş yapar.
        if (location == Routes.login || location == Routes.register) {
          return null;
        }
        if (!isSignedIn) return Routes.login;
        // Şifreyle giriş yapılmış olsa da ebeveyn alanı Face ID/PIN ile açılır.
        return location == Routes.parentLock ? null : Routes.parentLock;
      }
      final inParentArea =
          location.startsWith(Routes.parentHome) &&
          location != Routes.parentLock;
      return inParentArea ? null : Routes.parentHome;

    case DeviceMode.child:
      if (!isPaired) return location == Routes.pair ? null : Routes.pair;
      // Konum kurulumu bitene kadar yalnızca kurulum ve Yardım açılır.
      if (needsLocationSetup) {
        final allowed =
            location == Routes.childLocationSetup ||
            location == Routes.childHelp;
        return allowed ? null : Routes.childLocationSetup;
      }
      if (location == Routes.childLocationSetup) return Routes.childHome;
      return location.startsWith(Routes.childHome) ? null : Routes.childHome;
  }
}

String _childId(GoRouterState state) => state.pathParameters['childId']!;
