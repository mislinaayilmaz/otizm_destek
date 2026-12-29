import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/logic/companion_brain.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/services/listening_service.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/mood_log.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

enum _Phase { speaking, idle, listening, breathing }

/// Bulut ile sesli sohbet.
///
/// Çocuk mikrofona konuşur ya da hazır resimli cevaplardan birini seçer;
/// Bulut yavaş ve yumuşak bir sesle cevap verir, gerekirse birlikte nefes
/// egzersizi yapar veya oyun, video, telsiz, yardım önerir.
/// "Modunu seç"ten gelindiyse sohbet o duyguyla başlar.
class CompanionScreen extends ConsumerStatefulWidget {
  const CompanionScreen({super.key, this.mood});

  final Emotion? mood;

  @override
  ConsumerState<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends ConsumerState<CompanionScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _mouth = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  );

  CompanionBrain? _brain;
  CompanionReply? _reply;
  _Phase _phase = _Phase.idle;
  BreathPhase? _breath;
  String _caption = '';
  String _heard = '';
  String? _childSaid;
  bool? _canListen;

  static const _readingTime = Duration(seconds: 3);

  bool get _hasVoice => _speech is! SilentSpeechService;

  /// Ekrandan çıkılınca uzun süren işlemler (nefes egzersizi) dursun.
  bool _disposed = false;

  // dispose() içinde `ref` kullanılamadığı için servisler baştan alınır.
  late final SpeechService _speech = ref.read(guideSpeechProvider);
  late final ListeningService _ears = ref.read(listeningServiceProvider);

  @override
  void initState() {
    super.initState();
    _speech;
    _ears;
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _disposed = true;
    _mouth.dispose();
    _speech.stop();
    _ears.stop();
    super.dispose();
  }

  Future<void> _start() async {
    final child = ref.read(currentChildProvider).value;
    final settings = child?.settings;
    _brain = CompanionBrain(
      childName: child?.name ?? '',
      closed: {
        for (final action in CompanionAction.values)
          if (action.section != null &&
              settings != null &&
              !settings.enabledActivities.contains(action.section))
            action,
      },
    );
    _canListen = await _ears.initialize();
    if (_disposed) return;
    await _show(_brain!.greet(widget.mood));
  }

  Future<void> _say(String text) async {
    setState(() {
      _phase = _Phase.speaking;
      _caption = text;
    });
    // Ses kapalıyken ağız da oynamaz.
    final moves = _hasVoice && !MediaQuery.of(context).disableAnimations;
    if (moves) _mouth.repeat(reverse: true);
    await _speech.speak(text);
    if (_disposed) return;
    _mouth
      ..stop()
      ..value = 0;
  }

  Future<void> _show(CompanionReply reply) async {
    setState(() => _reply = reply);
    final mood = reply.mood;
    // Yalnızca duygu ebeveyn raporuna eklenir; sohbetin kendisi kaydedilmez.
    if (mood != null) ref.read(moodLogProvider).add(mood);
    await _say(reply.text);
    if (_disposed) return;
    setState(() => _phase = _Phase.idle);
    final now = reply.startNow;
    if (now == null) return;
    if (!_hasVoice) {
      // Ses yokken ekran, yazı okunmadan değişmesin.
      await Future<void>.delayed(_readingTime);
      if (_disposed) return;
    }
    await _perform(now);
  }

  Future<void> _answer(String said) async {
    setState(() => _childSaid = said);
    await _show(_brain!.respond(said));
  }

  Future<void> _toggleListening() async {
    if (_phase == _Phase.listening) {
      await _ears.stop();
      return;
    }
    await _speech.stop();
    setState(() {
      _phase = _Phase.listening;
      _heard = '';
    });
    await _ears.listen(
      onResult: (words, _) {
        if (!_disposed) setState(() => _heard = words);
      },
      onDone: () {
        if (_disposed || _phase != _Phase.listening) return;
        final said = _heard.trim();
        setState(() => _phase = _Phase.idle);
        if (said.isNotEmpty) {
          _answer(said);
        } else {
          _show(_brain!.respond(''));
        }
      },
    );
    // Telefonun sesi çeviremediği ilk denemede anlaşılır.
    final canListen = await _ears.initialize();
    if (!_disposed) setState(() => _canListen = canListen);
  }

  Future<void> _perform(CompanionAction action) async {
    switch (action) {
      case CompanionAction.breathe:
        await _breathe();
      case CompanionAction.games ||
          CompanionAction.videos ||
          CompanionAction.talkToParent:
        context.go(Routes.childActivity(action.section!));
      case CompanionAction.askForHelp:
        context.go(Routes.childHelp);
    }
  }

  /// Bulut nefes alırken büyür, verirken küçülür; çocuk onu izler.
  Future<void> _breathe() async {
    await _ears.stop();
    setState(() {
      _phase = _Phase.breathing;
      _reply = null;
    });
    for (final step in CompanionBrain.breathing) {
      if (_disposed) return;
      setState(() {
        _breath = step.phase;
        _caption = step.text;
      });
      await Future.wait([
        _speech.speak(step.text),
        Future<void>.delayed(step.duration),
      ]);
    }
    if (_disposed) return;
    setState(() => _breath = null);
    await _show(
      const CompanionReply(
        'Şimdi nasıl hissediyorsun? Bana söyleyebilir ya da bir resim seçebilirsin.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = _phase == _Phase.breathing;
    final quickReplies =
        _brain?.openQuickReplies ?? CompanionBrain.quickReplies;
    final face = switch (_phase) {
      _Phase.breathing => BulutFace.calm,
      _Phase.listening => BulutFace.listening,
      _ => BulutFace.happy,
    };
    final scale = switch (_breath) {
      BreathPhase.inhale => 1.18,
      BreathPhase.exhale => 0.86,
      _ => 1.0,
    };
    final breathStep = CompanionBrain.breathing
        .where((s) => s.phase == _breath)
        .firstOrNull;

    return ChildPage.activity(
      ActivityType.companion,
      trailing: ChildRoundButton(
        icon: Icons.volume_up_rounded,
        label: 'Tekrar dinle',
        onTap: _caption.isEmpty || busy ? null : () => _say(_caption),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          ChildUi.dockClearance,
        ),
        child: Column(
          children: [
            Expanded(
              flex: 1,
              child: LayoutBuilder(
                builder: (context, box) {
                  final size = (box.maxHeight * 1.15).clamp(0.0, 210.0);
                  if (size < 60) return const SizedBox.shrink();
                  return Center(
                    child: AnimatedScale(
                      scale: scale,
                      duration:
                          breathStep?.duration ??
                          const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      child: AnimatedBuilder(
                        animation: _mouth,
                        builder: (_, _) => BulutCharacter(
                          size: size,
                          face: face,
                          mouthOpen: _phase == _Phase.speaking
                              ? _mouth.value
                              : 0,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Konuşma balonu ve öneriler: sığmazsa kendi içinde kayar.
            Flexible(
              flex: 3,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_childSaid != null && !busy)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(
                          'Sen: $_childSaid',
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppColors.childTextSoft,
                          ),
                        ),
                      ),
                    _SpeechBubble(
                      text: _phase == _Phase.listening
                          ? (_heard.isEmpty ? 'Seni dinliyorum…' : _heard)
                          : _caption,
                      listening: _phase == _Phase.listening,
                    ),
                    if (!busy && (_reply?.actions ?? const []).isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          alignment: WrapAlignment.center,
                          children: [
                            for (final action in _reply!.actions)
                              _ActionPill(
                                action: action,
                                onTap: () => _perform(action),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Resimli cevaplar ve mikrofon her zaman görünür kalır.
            if (!busy) ...[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 92,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: quickReplies.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final quick = quickReplies[i];
                    return _QuickReplyCard(
                      quick: quick,
                      onTap: () => _answer(quick.text),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _MicButton(
                listening: _phase == _Phase.listening,
                available: _canListen ?? true,
                onTap: _toggleListening,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text, required this.listening});

  final String text;
  final bool listening;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 88),
      padding: const EdgeInsets.all(AppSpacing.md + 4),
      decoration: BoxDecoration(
        color: listening ? AppColors.aqua : AppColors.childSurface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontSize: 20, fontWeight: FontWeight.w600, height: 1.35),
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({required this.action, required this.onTap});

  final CompanionAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = action == CompanionAction.askForHelp
        ? AppColors.help
        : AppColors.sky;
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(100),
      child: InkWell(
        borderRadius: BorderRadius.circular(100),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md + 2,
            vertical: AppSpacing.sm + 4,
          ),
          child: Text(
            '${action.emoji}  ${action.label}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.childText,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickReplyCard extends StatelessWidget {
  const _QuickReplyCard({required this.quick, required this.onTap});

  final QuickReply quick;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: quick.text,
      child: Material(
        color: AppColors.childSurface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: onTap,
          child: SizedBox(
            width: 104,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Text(
                    quick.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  quick.text,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.childText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({
    required this.listening,
    required this.available,
    required this.onTap,
  });

  final bool listening;
  final bool available;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (!available) {
      return const Text(
        'Resimlerden birini seçerek konuşabilirsin.',
        style: TextStyle(fontSize: 16, color: AppColors.childTextSoft),
      );
    }
    return Semantics(
      button: true,
      label: listening ? 'Dinlemeyi bitir' : 'Konuşmak için dokun',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Material(
            color: listening ? AppColors.childSuccess : AppColors.sky,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox.square(
                dimension: 76,
                child: Icon(
                  listening ? Icons.stop_rounded : Icons.mic_rounded,
                  size: 40,
                  color: AppColors.childText,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              listening ? 'Bitirmek için dokun' : 'Konuşmak için dokun',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.childText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
