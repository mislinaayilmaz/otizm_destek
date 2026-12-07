import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/logic/screen_time_policy.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/location_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/location_setup_controller.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/app_theme.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

import 'break_screen.dart';

/// Tüm çocuk ekranlarını saran kabuk. Görevleri:
/// - Çocuk temasını uygulamak
/// - Kullanım süresini saymak ve kısıtlamaları uygulamak
/// - Konumu düzenli aralıklarla ebeveyne göndermek
/// - Her ekranın altında aynı yerde Yardım düğmesini göstermek
/// - Ebeveyn telsizdeyse "Ailen telsizde" şeridini göstermek
class ChildShell extends ConsumerStatefulWidget {
  const ChildShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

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
    final children = ref.read(childRepositoryProvider);
    final location = ref.read(locationServiceProvider);
    // İzin durumu da yazılır: ebeveyn, konum gelmiyorsa nedenini görür.
    await ref.read(locationStateReporterProvider).report(childId);
    final fix = await location.current();
    if (fix == null) return;
    await children.updateLocation(
      childId,
      fix.latitude,
      fix.longitude,
      accuracyM: fix.accuracyM,
    );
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

    final location = widget.location;
    final onHelp = location == Routes.childHelp;
    final onWalkie = location == Routes.childActivity(ActivityType.walkie);

    // Yardım her zaman ulaşılabilir: mola ekranında bile.
    final Widget content = status == ScreenTimeStatus.allowed || onHelp
        ? widget.child
        : BreakScreen(status: status);

    return Theme(
      data: AppTheme.child(),
      child: MediaQuery(
        // Ebeveyn animasyonları kapattıysa tüm geçişler durağanlaşır.
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: settings?.animationsEnabled == false),
        child: Material(
          color: AppColors.childBackground,
          child: Stack(
            fit: StackFit.expand,
            children: [
              content,
              if (!onWalkie && !onHelp) const _WalkieCallBanner(),
              if (!onHelp)
                Align(alignment: Alignment.bottomCenter, child: ChildDock()),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ebeveyn telsiz ekranındaysa üstte görünen şerit: dokununca telsiz açılır.
class _WalkieCallBanner extends ConsumerStatefulWidget {
  const _WalkieCallBanner();

  @override
  ConsumerState<_WalkieCallBanner> createState() => _WalkieCallBannerState();
}

class _WalkieCallBannerState extends ConsumerState<_WalkieCallBanner> {
  // Ebeveynin uygulaması kapanırsa "buradayım" işareti eskir; yeni veri
  // gelmese de şerit kendiliğinden kaybolsun.
  late final Timer _recheck = Timer.periodic(
    const Duration(seconds: 15),
    (_) => setState(() {}),
  );

  @override
  void dispose() {
    _recheck.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _recheck;
    final childId = ref.watch(pairedChildIdProvider);
    if (childId == null) return const SizedBox.shrink();
    final presence = ref.watch(walkiePresenceProvider(childId)).value;
    if (presence == null || !presence.isHere(WalkieRole.parent)) {
      return const SizedBox.shrink();
    }

    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Material(
            color: AppColors.rose,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            elevation: 2,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: () =>
                  context.go(Routes.childActivity(ActivityType.walkie)),
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('📻', style: TextStyle(fontSize: 28)),
                    SizedBox(width: AppSpacing.sm + 4),
                    Flexible(
                      child: Text(
                        'Ailen telsizde · Konuşmak için dokun',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.childText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
