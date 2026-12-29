import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

import 'break_screen.dart';
import 'child_banners.dart';

/// Tüm çocuk ekranlarını saran kabuk. Görevleri:
/// - Çocuk temasını uygulamak
/// - Kullanım süresini saymak ve kısıtlamaları uygulamak
/// - Konumu düzenli aralıklarla ebeveyne göndermek
/// - Her ekranın altında aynı yerde Yardım düğmesini göstermek
/// - Aileden haber varsa üstte şerit göstermek (bkz. [ChildBanners])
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
    final isOpen =
        status == ScreenTimeStatus.allowed ||
        onHelp ||
        ScreenTimePolicy.alwaysOpen.any(
          (section) => location == Routes.childActivity(section),
        );
    final Widget content = isOpen
        ? widget.child
        : BreakScreen(
            status: status,
            sections: [
              for (final section in ScreenTimePolicy.alwaysOpen)
                // Sakinleş ebeveynin aç/kapat listesinde yoktur, hep açıktır.
                if (section == ActivityType.calm ||
                    (settings?.enabledActivities.contains(section) ?? true))
                  section,
            ],
          );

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
              ChildBanners(location: location, child: content),
              if (!onHelp)
                Align(alignment: Alignment.bottomCenter, child: ChildDock()),
            ],
          ),
        ),
      ),
    );
  }
}
