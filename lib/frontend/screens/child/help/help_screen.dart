import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/logic/credential_rules.dart';
import 'package:otizm_destek/backend/logic/help_call_policy.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/services/phone_call_service.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/help_call_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Acil yardım: açıldığı anda ebeveynin telefonuna çağrı (konumla) gider.
///
/// Çocuğa sakin bir dille ne olduğu söylenir. İnternet yoksa veya cevap
/// gecikirse "Aileni ara" çıkar; ebeveyn "geliyorum" dediğinde ekran değişir.
/// Yanlışlıkla basıldıysa tek dokunuşla iptal edilir.
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  late final HelpCallController _calls = ref.read(helpCallControllerProvider);

  EmergencyAlert? _alert;

  /// Bulunulan adımın bekleme süresi doldu mu? (bkz. [HelpCallPolicy.stage])
  bool _late = false;
  Timer? _wait;

  /// Arama açılamadıysa numara ekrana yazılır.
  bool _dialFailed = false;

  /// Aynı durum iki kez söylenmesin.
  HelpStage? _spoken;

  HelpStage get _stage => HelpCallPolicy.stage(_alert, late: _late);

  @override
  void initState() {
    super.initState();
    _waitFor(HelpCallPolicy.sendTimeout);
    _start();
  }

  @override
  void dispose() {
    _wait?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final alert = await _calls.start();
    if (!mounted || alert == null) return;
    // Daha önce başlamış bir çağrıya dönülmüş olabilir: beklenen süre sayılır.
    final age = DateTime.now().difference(alert.createdAt);
    _waitFor(
      (alert.sent ? HelpCallPolicy.answerTimeout : HelpCallPolicy.sendTimeout) -
          age,
    );
    _show(alert);
    ref.listenManual(
      alertProvider((childId: alert.childId, alertId: alert.id)),
      (_, next) => next.whenData(_onUpdate),
      fireImmediately: true,
    );
  }

  void _onUpdate(EmergencyAlert? alert) {
    // Ebeveyn gelip çağrıyı kapatınca ekran birden değişmesin.
    if (alert == null || alert.status == AlertStatus.cancelled) return;
    final justSent = alert.sent && !(_alert?.sent ?? false);
    if (justSent) _waitFor(HelpCallPolicy.answerTimeout);
    _show(alert);
  }

  void _show(EmergencyAlert alert) {
    setState(() => _alert = alert);
    _speak();
  }

  void _waitFor(Duration time) {
    _wait?.cancel();
    _late = time <= Duration.zero;
    if (_late) return;
    _wait = Timer(time, () {
      setState(() => _late = true);
      _speak();
    });
  }

  /// "Ailen geliyor" haberini her ekranda `ChildBanners` söyler.
  void _speak() {
    final stage = _stage;
    if (stage == _spoken) return;
    _spoken = stage;
    if (stage == HelpStage.sending || stage == HelpStage.coming) return;
    final (title, message) = _texts(stage, _phone);
    ref.read(speechServiceProvider).speak('$title $message');
  }

  String? get _phone => ref.read(currentChildProvider).value?.helpPhone;

  static (String, String) _texts(HelpStage stage, String? phone) =>
      switch (stage) {
        HelpStage.sending => ('Ailene haber veriyorum…', 'Biraz bekle.'),
        HelpStage.unreachable => (
          'Ailene henüz ulaşamadım.',
          phone == null
              ? 'Yanında bir büyük varsa ondan yardım iste. '
                    'Haberin hazır, birazdan kendiliğinden gidecek.'
              : 'Aileni arayabilirsin. '
                    'Haberin hazır, birazdan kendiliğinden gidecek.',
        ),
        HelpStage.delivered => (
          'Ailene haber verdim.',
          'Sakin ol, güvendesin. Birazdan seninle olacaklar. '
              'Beklerken yavaşça nefes alabilirsin.',
        ),
        HelpStage.unanswered => (
          'Ailen haberi henüz görmedi.',
          phone == null
              ? 'Haberin onları bekliyor. '
                    'Yanında bir büyük varsa ondan yardım iste.'
              : 'Haberin onları bekliyor. İstersen aileni ara.',
        ),
        HelpStage.coming => (
          'Ailen geliyor! 💛',
          'Haberini gördüler ve yanına geliyorlar.',
        ),
      };

  Future<void> _dial(String phone) async {
    final ok = await ref.read(phoneCallerProvider).call(phone);
    if (mounted) setState(() => _dialFailed = !ok);
  }

  void _cancel() {
    _calls.cancel(_alert);
    context.go(Routes.childHome);
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(currentChildProvider).value?.helpPhone;
    final stage = _stage;
    final coming = stage == HelpStage.coming;
    final needsCall =
        stage == HelpStage.unreachable || stage == HelpStage.unanswered;
    final (title, message) = _texts(stage, phone);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: coming ? AppColors.mint : AppColors.childBackground,
      body: SafeArea(
        // Küçük ekranda veya büyük yazıda sığmazsa kayar.
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: AppSpacing.page,
                child: Column(
                  children: [
                    // Geri: ana ekrana döner; çağrı güvenlik için açık kalır
                    // (iptal yalnızca "Yanlışlıkla bastım" ile).
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ChildRoundButton(
                        icon: Icons.arrow_back_rounded,
                        label: 'Geri',
                        onTap: () => context.go(Routes.childHome),
                      ),
                    ),
                    const Spacer(),
                    BulutCharacter(
                      size: needsCall ? 140 : 200,
                      face: coming ? BulutFace.happy : BulutFace.calm,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: text.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: text.bodyLarge,
                    ),
                    if (_dialFailed && needsCall && phone != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Bu cihaz arama yapamıyor. Numarayı bir büyüğe '
                        'göster:\n${CredentialRules.formatTrPhone(phone)}',
                        textAlign: TextAlign.center,
                        style: text.titleLarge,
                      ),
                    ],
                    const Spacer(),
                    const SizedBox(height: AppSpacing.lg),
                    ..._buttons(
                      coming: coming,
                      phoneToCall: needsCall ? phone : null,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Her durumda tek belirgin düğme vardır; ötekiler çerçeveli durur.
  List<Widget> _buttons({required bool coming, required String? phoneToCall}) {
    const gap = SizedBox(height: AppSpacing.md);
    if (coming) {
      return [
        ChildButton(
          label: 'Ailemle konuş',
          icon: Icons.mic_rounded,
          color: AppColors.rose,
          onPressed: () =>
              context.go(Routes.childActivity(ActivityType.walkie)),
        ),
        gap,
        ChildButton(
          label: 'Ana ekran',
          secondary: true,
          onPressed: () => context.go(Routes.childHome),
        ),
      ];
    }
    return [
      if (phoneToCall != null) ...[
        ChildButton(
          label: 'Aileni ara',
          icon: Icons.phone_rounded,
          color: AppColors.mint,
          onPressed: () => _dial(phoneToCall),
        ),
        gap,
      ],
      ChildButton(
        label: 'Birlikte nefes alalım',
        color: AppColors.aqua,
        secondary: phoneToCall != null,
        onPressed: () => context.go(Routes.childActivity(ActivityType.calm)),
      ),
      gap,
      ChildButton(
        label: 'Yanlışlıkla bastım',
        secondary: true,
        onPressed: _cancel,
      ),
    ];
  }
}
