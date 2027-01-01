import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/state/parent_lock_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'widgets/parent_watchers.dart';

/// Ebeveyn alanının alt menülü kabuğu.
///
/// - Dört sekme: Ana Sayfa, Konum, Telsiz, Ayarlar
/// - Yardım çağrısını, telsizi ve bağlanmak isteyen telefonu dinler
///   (bkz. [ParentWatchers])
/// - Uygulama arka planda [_autoLockAfter] süreden uzun kalırsa yeniden kilitlenir
class ParentShell extends ConsumerStatefulWidget {
  const ParentShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  ConsumerState<ParentShell> createState() => _ParentShellState();
}

class _ParentShellState extends ConsumerState<ParentShell>
    with WidgetsBindingObserver {
  static const _autoLockAfter = Duration(minutes: 2);
  static const _tabs = [
    Routes.parentHome,
    Routes.parentLocation,
    Routes.parentWalkie,
    Routes.parentSettings,
  ];

  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _backgroundedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final since = _backgroundedAt;
      _backgroundedAt = null;
      if (since != null && DateTime.now().difference(since) > _autoLockAfter) {
        ref.read(parentUnlockedProvider.notifier).lock();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final index = _tabs.indexOf(widget.location);

    return Scaffold(
      body: Stack(
        children: [
          widget.child,
          ParentWatchers(location: widget.location),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index < 0 ? 0 : index,
        onDestinationSelected: (i) => context.go(_tabs[i]),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: context.strings.tabHome,
          ),
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on_rounded),
            label: context.strings.location,
          ),
          NavigationDestination(
            icon: Icon(Icons.mic_none_rounded),
            selectedIcon: Icon(Icons.mic_rounded),
            label: context.strings.walkie,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: context.strings.settings,
          ),
        ],
      ),
    );
  }
}
