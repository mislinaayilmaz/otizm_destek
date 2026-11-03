import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/logic/screen_time_policy.dart';
import 'package:otizm_destek/backend/models/activity_type.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/location_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/app_theme.dart';

import 'break_screen.dart';

/// Tüm çocuk ekranlarını saran kabuk. Görevleri:
/// - Çocuk temasını uygulamak
/// - Kullanım süresini saymak ve kısıtlamaları uygulamak
/// - Konumu düzenli aralıklarla ebeveyne göndermek
/// - Her ekranda aynı yerde "sakinleşme" butonu göstermek
class ChildShell extends ConsumerStatefulWidget {
  const ChildShell({
    super.key,
    required this.child,
    this.showCalmButton = true,
  });

  final Widget child;
  final bool showCalmButton;

  @override
  ConsumerState<ChildShell> createState() => _ChildShellState();
}

class _ChildShellState extends ConsumerState<ChildShell> {
  static const _usageTick = Duration(minutes: 1);

  /// Pil tüketimini sınırlamak için konum seyrek gönderilir.
  static const _locationInterval = Duration(minutes: 5);

  Timer? _usageTimer;
  Timer? _locationTimer;

  @override
  void initState() {
    super.initState();
    _usageTimer = Timer.periodic(_usageTick, (_) => _countMinute());
    _locationTimer = Timer.periodic(
      _locationInterval,
      (_) => _reportLocation(),
    );
    _reportLocation();
  }

  @override
  void dispose() {
    _usageTimer?.cancel();
    _locationTimer?.cancel();
    super.dispose();
  }

  Future<void> _countMinute() async {
    final storage = ref.read(localStorageProvider);
    final now = DateTime.now();
    await storage.setUsedMinutesOn(now, storage.usedMinutesOn(now) + 1);
    // Kısıtlamalar yeniden değerlendirilsin.
    if (mounted) setState(() {});
  }

  Future<void> _reportLocation() async {
    final childId = ref.read(pairedChildIdProvider);
    if (childId == null) return;
    final position = await ref.read(locationServiceProvider).currentPosition();
    if (position == null || !mounted) return;
    await ref
        .read(childRepositoryProvider)
        .updateLocation(childId, position.latitude, position.longitude);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(currentChildProvider).value?.settings;
    final now = DateTime.now();

    final status = settings == null
        ? ScreenTimeStatus.allowed
        : ScreenTimePolicy.evaluate(
            settings: settings,
            now: now,
            usedMinutesToday: ref.read(localStorageProvider).usedMinutesOn(now),
          );

    final animationsOff = settings?.animationsEnabled == false;

    return Theme(
      data: AppTheme.child(),
      child: MediaQuery(
        // Ebeveyn animasyonları kapattıysa tüm geçişler durağanlaşır.
        data: MediaQuery.of(context).copyWith(disableAnimations: animationsOff),
        child: status == ScreenTimeStatus.allowed
            ? Stack(
                fit: StackFit.expand,
                children: [
                  widget.child,
                  if (widget.showCalmButton) const _CalmButton(),
                ],
              )
            : BreakScreen(status: status),
      ),
    );
  }
}

/// Zor anlarda tek dokunuşla sakinleşme köşesine götürür.
class _CalmButton extends StatelessWidget {
  const _CalmButton();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 20,
      bottom: 20,
      child: SafeArea(
        child: Semantics(
          button: true,
          label: 'Sakinleşme köşesi',
          child: Material(
            color: AppColors.calmTeal,
            shape: const CircleBorder(),
            elevation: 2,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.go(Routes.childActivity(ActivityType.calm)),
              child: const SizedBox.square(
                dimension: 72,
                child: Center(
                  child: Text('🫧', style: TextStyle(fontSize: 36)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
