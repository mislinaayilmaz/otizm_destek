import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/logic/help_call_policy.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// Çocuk ekranlarının üstündeki aile haberleri: "Ailen geliyor" ve
/// "Ailen telsizde". Aynı anda tek şerit görünür ve ekranı aşağı iter;
/// geri düğmesinin üstüne binmez.
class ChildBanners extends ConsumerStatefulWidget {
  const ChildBanners({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  ConsumerState<ChildBanners> createState() => _ChildBannersState();
}

class _ChildBannersState extends ConsumerState<ChildBanners> {
  /// "Ailen geliyor" sesli olarak söylenmiş çağrılar.
  final _announced = <String>{};

  // Ebeveynin uygulaması kapanırsa "buradayım" işareti eskir; yeni veri
  // gelmese de şerit kendiliğinden kaybolsun.
  late final Timer _recheck;

  bool get _onHelp => widget.location == Routes.childHelp;
  bool get _onWalkie =>
      widget.location == Routes.childActivity(ActivityType.walkie);

  bool get _onCalm =>
      widget.location == Routes.childActivity(ActivityType.calm);

  @override
  void initState() {
    super.initState();
    _recheck = Timer.periodic(
      const Duration(seconds: 15),
      (_) => setState(() {}),
    );
    final childId = ref.read(pairedChildIdProvider);
    if (childId == null) return;
    ref.listenManual(
      openAlertsProvider(childId),
      (_, next) => next.whenData(_announceComing),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _recheck.cancel();
    super.dispose();
  }

  bool _isComing(List<EmergencyAlert> open) =>
      HelpCallPolicy.ongoing(open, DateTime.now())?.status ==
      AlertStatus.acknowledged;

  /// Haber, çocuk hangi ekranda olursa olsun bir kez söylenir. Telsizde
  /// söylenmez: canlı konuşmanın sesine karışır, şerit yeter. Sakinleş'te
  /// Bulut kendi sohbetinin içinde söyler.
  void _announceComing(List<EmergencyAlert> open) {
    if (!_isComing(open) || !_announced.add(open.first.id)) return;
    if (_onWalkie || _onCalm) return;
    ref
        .read(guideSpeechProvider)
        .speak(ref.read(stringsProvider).familyComingSpoken);
  }

  Widget? _banner(BuildContext context) {
    final childId = ref.watch(pairedChildIdProvider);
    if (childId == null || _onHelp) return null;
    final coming = _isComing(
      ref.watch(openAlertsProvider(childId)).value ?? const [],
    );
    final presence = ref.watch(walkiePresenceProvider(childId)).value;
    final calling =
        !_onWalkie && (presence?.isHere(WalkieRole.parent) ?? false);

    if (calling) {
      return _Banner(
        emoji: '📻',
        text: coming
            ? context.strings.bannerComingTalk
            : context.strings.bannerWalkieTalk,
        color: AppColors.rose,
        onTap: () => context.go(Routes.childActivity(ActivityType.walkie)),
      );
    }
    if (coming) {
      return _Banner(
        emoji: '💛',
        text: context.strings.familyComing,
        color: AppColors.mint,
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner(context);
    return Column(
      children: [
        banner ?? const SizedBox.shrink(),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: banner != null,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.emoji,
    required this.text,
    required this.color,
    this.onTap,
  });

  final String emoji;
  final String text;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
          AppSpacing.xs,
        ),
        child: Semantics(
          liveRegion: true,
          button: onTap != null,
          child: Material(
            color: color,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: ChildUi.minTouchSize,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ExcludeSemantics(
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 28),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          text,
                          style: const TextStyle(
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
      ),
    );
  }
}
