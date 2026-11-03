import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/auth_controller.dart';
import 'package:otizm_destek/backend/state/device_mode_controller.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/screens/auth/login_screen.dart';
import 'package:otizm_destek/frontend/screens/auth/register_screen.dart';
import 'package:otizm_destek/frontend/screens/child/activities/calm_corner_screen.dart';
import 'package:otizm_destek/frontend/screens/child/activities/communication_board_screen.dart';
import 'package:otizm_destek/frontend/screens/child/activities/emotion_screen.dart';
import 'package:otizm_destek/frontend/screens/child/activities/matching_game_screen.dart';
import 'package:otizm_destek/frontend/screens/child/activities/visual_schedule_screen.dart';
import 'package:otizm_destek/frontend/screens/child/child_home_screen.dart';
import 'package:otizm_destek/frontend/screens/child/shell/child_shell.dart';
import 'package:otizm_destek/frontend/screens/pairing/pairing_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/add_child_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/child_detail_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/location_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/parent_dashboard_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/parent_settings_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/reports_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/restrictions_screen.dart';
import 'package:otizm_destek/frontend/screens/parent/schedule_editor_screen.dart';
import 'package:otizm_destek/frontend/screens/welcome/mode_select_screen.dart';

import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Mod, oturum veya eşleşme değişince yönlendirme kuralları yeniden çalışır.
  final refresh = ValueNotifier(0);
  ref.listen(deviceModeProvider, (_, _) => refresh.value++);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.listen(pairedChildIdProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: Routes.welcome,
    refreshListenable: refresh,
    redirect: (context, state) => _redirect(
      location: state.matchedLocation,
      mode: ref.read(deviceModeProvider),
      isSignedIn: ref.read(authControllerProvider) != null,
      isPaired: ref.read(pairedChildIdProvider) != null,
    ),
    routes: [
      GoRoute(
        path: Routes.welcome,
        builder: (_, _) => const ModeSelectScreen(),
      ),

      // --- Ebeveyn ---
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.register, builder: (_, _) => const RegisterScreen()),
      GoRoute(
        path: Routes.parentHome,
        builder: (_, _) => const ParentDashboardScreen(),
        routes: [
          GoRoute(path: 'add-child', builder: (_, _) => const AddChildScreen()),
          GoRoute(
            path: 'settings',
            builder: (_, _) => const ParentSettingsScreen(),
          ),
          GoRoute(
            path: 'child/:childId',
            builder: (_, state) => ChildDetailScreen(childId: _childId(state)),
            routes: [
              GoRoute(
                path: 'restrictions',
                builder: (_, state) =>
                    RestrictionsScreen(childId: _childId(state)),
              ),
              GoRoute(
                path: 'schedule',
                builder: (_, state) =>
                    ScheduleEditorScreen(childId: _childId(state)),
              ),
              GoRoute(
                path: 'location',
                builder: (_, state) => LocationScreen(childId: _childId(state)),
              ),
              GoRoute(
                path: 'reports',
                builder: (_, state) => ReportsScreen(childId: _childId(state)),
              ),
            ],
          ),
        ],
      ),

      // --- Çocuk ---
      GoRoute(path: Routes.pair, builder: (_, _) => const PairingScreen()),
      ShellRoute(
        // Tüm çocuk ekranları ortak kabuğun içinde açılır:
        // çocuk teması, ekran süresi kontrolü, konum gönderimi, sakinleşme butonu.
        builder: (_, state, child) => ChildShell(
          showCalmButton:
              state.matchedLocation != Routes.childActivity(ActivityType.calm),
          child: child,
        ),
        routes: [
          GoRoute(
            path: Routes.childHome,
            builder: (_, _) => const ChildHomeScreen(),
            routes: [
              for (final activity in ActivityType.values)
                GoRoute(
                  path: activity.name,
                  builder: (_, _) => _activityScreen(activity),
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

/// Cihaz moduna göre kullanıcının bulunabileceği yerleri belirler.
String? _redirect({
  required String location,
  required DeviceMode mode,
  required bool isSignedIn,
  required bool isPaired,
}) {
  switch (mode) {
    case DeviceMode.unset:
      return location == Routes.welcome ? null : Routes.welcome;

    case DeviceMode.parent:
      final onAuthPage =
          location == Routes.login || location == Routes.register;
      if (!isSignedIn) return onAuthPage ? null : Routes.login;
      return location.startsWith(Routes.parentHome) ? null : Routes.parentHome;

    case DeviceMode.child:
      if (!isPaired) return location == Routes.pair ? null : Routes.pair;
      return location.startsWith(Routes.childHome) ? null : Routes.childHome;
  }
}

String _childId(GoRouterState state) => state.pathParameters['childId']!;

Widget _activityScreen(ActivityType activity) => switch (activity) {
  ActivityType.schedule => const VisualScheduleScreen(),
  ActivityType.communication => const CommunicationBoardScreen(),
  ActivityType.emotions => const EmotionScreen(),
  ActivityType.matching => const MatchingGameScreen(),
  ActivityType.calm => const CalmCornerScreen(),
};
