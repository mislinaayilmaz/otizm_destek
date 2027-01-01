import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/logic/calm_guide.dart';
import 'package:otizm_destek/backend/logic/companion_brain.dart';
import 'package:otizm_destek/backend/logic/help_call_policy.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/services/listening_service.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/mood_log.dart';
import 'package:otizm_destek/backend/state/pairing_controller.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'bulut_orb.dart';

/// Sakinleş: Bulut çocukla konuşur, cevabını dinler ve ona göre sürdürür.
///
/// Ne söyleneceğine [CalmGuide] karar verir; bu ekran sözü okur, sonra dinler
/// ya da resme dokunulmasını bekler. Çocuk susarsa Bulut kendisi masal
/// anlatır, sonunda susup yalnızca nefes alır. Bulut'a dokununca da susar.
class CalmCornerScreen extends ConsumerStatefulWidget {
  const CalmCornerScreen({super.key});

  @override
  ConsumerState<CalmCornerScreen> createState() => _CalmCornerScreenState();
}

class _CalmCornerScreenState extends ConsumerState<CalmCornerScreen>
    with SingleTickerProviderStateMixin {
  // dispose() içinde `ref` kullanılamadığı için servisler baştan alınır.
  late final SpeechService _speech = ref.read(guideSpeechProvider);
  late final ListeningService _ears = ref.read(listeningServiceProvider);
  late final _clock = AnimationController(
    vsync: this,
    duration: ChildUi.breathHalfCycle * 2,
  );
  late final AppLifecycleListener _lifecycle;
  late final CalmGuide _guide = CalmGuide(
    strings: ref.read(stringsProvider),
    childName: ref.read(currentChildProvider).value?.name ?? '',
    canTalkToFamily: ref
        .read(childSettingsProvider)
        .enabledActivities
        .contains(ActivityType.walkie),
  );

  final _voice = ValueNotifier<double>(0);
  CalmTurn _turn = const CalmTurn('');
  OrbMode _mode = OrbMode.waiting;
  BreathStep? _breath;
  String _heard = '';

  /// İzin var ve telefon sesi çevirebiliyor: Bulut kendiliğinden dinler.
  bool _hears = false;

  /// İzin hiç verilmemiş: düğme gösterilir. Sakinleşmeye gelen çocuğun
  /// karşısına kendiliğinden izin penceresi çıkmaz.
  bool _canAskMic = false;

  bool _familyComing = false;

  /// Her yeni sözde artar; yarıda kesilen konuşmanın devamı yok sayılır.
  int _round = 0;
  Timer? _silence;

  bool _isOver(int round) => !mounted || round != _round;

  @override
  void initState() {
    super.initState();
    _speech;
    // Uygulama arka plana geçince mikrofon ve ses açık kalmasın.
    _lifecycle = AppLifecycleListener(onHide: _hush);
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ebeveyn animasyonları kapattıysa (ChildShell → MediaQuery) Bulut durur.
    if (MediaQuery.of(context).disableAnimations) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _round++;
    _silence?.cancel();
    _lifecycle.dispose();
    _clock.dispose();
    _voice.dispose();
    _speech.stop();
    _ears.stop();
    super.dispose();
  }

  Future<void> _start() async {
    final childId = ref.read(pairedChildIdProvider);
    var called = false;
    if (childId != null) {
      final calls = openAlertsProvider(childId);
      final call = _ongoing(ref.read(calls).value);
      called = call != null;
      _familyComing = call?.status == AlertStatus.acknowledged;
      ref.listenManual(calls, (_, next) => _onCalls(next.value));
    }
    final allowed = await _ears.isAllowed();
    final hears = allowed && await _ears.initialize();
    if (!mounted) return;
    setState(() {
      _hears = hears;
      _canAskMic = !allowed;
    });
    await _play(_guide.start(waitingForFamily: called));
  }

  static EmergencyAlert? _ongoing(List<EmergencyAlert>? open) =>
      HelpCallPolicy.ongoing(open ?? const [], DateTime.now());

  /// "Ailen geliyor" haberini bu ekranda şerit değil Bulut söyler; iki ses
  /// üst üste binmesin.
  void _onCalls(List<EmergencyAlert>? open) {
    final coming = _ongoing(open)?.status == AlertStatus.acknowledged;
    if (coming && !_familyComing) _play(_guide.familyIsComing());
    _familyComing = coming;
  }

  /// Bulut'un sözünü baştan sona oynatır: söyle, sonra dinle, bekle, birlikte
  /// nefes al veya kendiliğinden sürdür.
  Future<void> _play(CalmTurn turn) async {
    final round = ++_round;
    _silence?.cancel();
    final action = turn.action;
    if (action != null) return _open(action);
    setState(() {
      _turn = turn;
      _mode = OrbMode.speaking;
      _breath = null;
    });
    // Mikrofon açıkken konuşulursa Bulut kendi sesini duyar.
    await _ears.stop();
    if (_isOver(round)) return;
    await _say(turn.text);
    if (_isOver(round)) return;

    if (turn.resting) {
      setState(() => _mode = OrbMode.resting);
    } else if (turn.asks) {
      await _waitForAnswer(round);
    } else {
      turn.breathe
          ? await _breatheTogether(round)
          : await Future<void>.delayed(ChildUi.pauseBetweenLines);
      if (!_isOver(round)) await _play(_guide.goOn());
    }
  }

  Future<void> _say(String text) => Future.wait([
    _speech.speak(text),
    // Ses kapalıyken yazıyı okumaya yetecek kadar beklenir.
    if (_speech is SilentSpeechService)
      Future<void>.delayed(Duration(milliseconds: 1500 + 60 * text.length)),
  ]);

  Future<void> _waitForAnswer(int round) async {
    _silence = Timer(ChildUi.answerPatience, () => _play(_guide.goOn()));
    _voice.value = 0;
    setState(() {
      _heard = '';
      _mode = _hears ? OrbMode.listening : OrbMode.waiting;
    });
    if (!_hears) return;
    await _ears.listen(
      patience: ChildUi.answerPatience * 2,
      onLevel: (level) {
        if (!_isOver(round)) _voice.value = level;
      },
      onResult: (words, _) {
        if (_isOver(round) || words.trim().isEmpty) return;
        _silence?.cancel();
        setState(() => _heard = words.trim());
      },
      onDone: () {
        if (_isOver(round)) return;
        if (_heard.isEmpty) {
          setState(() => _mode = OrbMode.waiting);
        } else {
          _answer(_heard);
        }
      },
    );
    // Telefonun sesi çeviremediği ilk denemede anlaşılır.
    final hears = await _ears.initialize();
    if (mounted && !hears) setState(() => _hears = false);
  }

  void _answer(String said) {
    final turn = _guide.answer(said);
    final mood = turn.mood;
    // Yalnızca duygu ebeveyn raporuna eklenir; sohbetin kendisi kaydedilmez.
    if (mood != null) ref.read(moodLogProvider).add(mood);
    _play(turn);
  }

  Future<void> _breatheTogether(int round) async {
    setState(() => _mode = OrbMode.breathing);
    for (final step in CompanionBrain.breathing(ref.read(stringsProvider))) {
      if (_isOver(round)) return;
      setState(() => _breath = step);
      await Future.wait([
        _speech.speak(step.text),
        Future<void>.delayed(step.duration),
      ]);
    }
  }

  void _choose(CalmChoice choice) {
    final action = choice.action;
    action == null ? _play(_guide.choose(choice)) : _open(action);
  }

  void _open(CompanionAction action) {
    final section = action.section;
    context.go(
      section == null ? Routes.childHelp : Routes.childActivity(section),
    );
  }

  void _touchBulut() =>
      _play(_turn.resting ? _guide.wakeUp() : _guide.beQuiet());

  /// Söz söylemeden susar.
  void _hush() {
    _round++;
    _silence?.cancel();
    _speech.stop();
    _ears.stop();
    setState(() {
      _turn = _guide.beQuiet();
      _mode = OrbMode.resting;
      _breath = null;
    });
  }

  Future<void> _allowMic() async {
    final hears = await _ears.initialize();
    if (!mounted) return;
    setState(() {
      _hears = hears;
      _canAskMic = false;
    });
    if (hears && _mode == OrbMode.waiting) {
      _silence?.cancel();
      await _waitForAnswer(++_round);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return ChildPage.activity(
      ActivityType.calm,
      trailing: ChildRoundButton(
        icon: Icons.volume_up_rounded,
        label: strings.calmReplay,
        onTap: () => _play(_turn),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          ChildUi.dockClearance,
        ),
        child: LayoutBuilder(
          builder: (context, box) => Column(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  hint: _turn.resting
                      ? strings.calmHintWake
                      : strings.calmHintQuiet,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _touchBulut,
                    child: BulutOrb(
                      clock: _clock,
                      voice: _voice,
                      mode: _mode,
                      breath: _breath,
                      picture: _turn.picture,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _status(context),
              const SizedBox(height: AppSpacing.sm),
              // Uzun söz sığmazsa kendi içinde kayar.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: box.maxHeight * 0.32),
                child: SingleChildScrollView(
                  child: Text(
                    _breath?.text ?? _turn.text,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
              if (_turn.choices.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 100,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: AppSpacing.sm,
                    children: [
                      for (final choice in _turn.choices)
                        Flexible(
                          child: SizedBox(
                            width: 120,
                            height: double.infinity,
                            child: AnswerCard(
                              emoji: choice.emoji,
                              text: choice.label,
                              onTap: () => _choose(choice),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (_canAskMic && _turn.asks) ...[
                const SizedBox(height: AppSpacing.sm),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    minimumSize: const Size.square(ChildUi.minTouchSize),
                    foregroundColor: AppColors.childText,
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: _allowMic,
                  icon: const Icon(Icons.mic_rounded, size: 28),
                  label: Text(strings.calmTapToTalk),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Bulut'un ne yaptığı yazıyla da söylenir; yalnızca renge ve harekete
  /// bağlı kalmaz.
  Widget _status(BuildContext context) {
    final strings = context.strings;
    if (_mode == OrbMode.resting) {
      final still = MediaQuery.of(context).disableAnimations;
      return AnimatedBuilder(
        animation: _clock,
        builder: (_, _) => _StatusLine(
          Icons.air_rounded,
          still
              ? strings.calmBreatheStill
              : BulutOrb.isInhaling(_clock.value)
              ? strings.calmBreatheIn
              : strings.calmBreatheOut,
        ),
      );
    }
    return switch (_mode) {
      OrbMode.listening => _StatusLine(
        Icons.mic_rounded,
        _heard.isEmpty ? strings.calmListening : strings.calmHeard(_heard),
      ),
      OrbMode.waiting => _StatusLine(
        Icons.touch_app_rounded,
        strings.calmTouchPicture,
      ),
      _ => _StatusLine(Icons.graphic_eq_rounded, strings.calmSpeaking),
    };
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 22, color: AppColors.childTextSoft),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.childTextSoft,
            ),
          ),
        ),
      ],
    );
  }
}
