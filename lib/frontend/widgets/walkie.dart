import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/voice_message.dart';
import 'package:otizm_destek/backend/services/voice_audio_service.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';

/// Telsizin bas-konuş düğmesi: basılı tutulduğu sürece kaydeder,
/// bırakınca kaydı [onRecorded] ile verir.
class PushToTalkButton extends ConsumerStatefulWidget {
  const PushToTalkButton({
    super.key,
    required this.onRecorded,
    required this.color,
    required this.activeColor,
    this.size = 120,
    this.idleLabel = 'Basılı tut ve konuş',
    this.labelStyle,
  });

  final Future<void> Function(RecordedClip clip) onRecorded;
  final Color color;
  final Color activeColor;
  final double size;
  final String idleLabel;
  final TextStyle? labelStyle;

  @override
  ConsumerState<PushToTalkButton> createState() => _PushToTalkButtonState();
}

enum _PttState { idle, recording, sending }

class _PushToTalkButtonState extends ConsumerState<PushToTalkButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  _PttState _state = _PttState.idle;
  Timer? _limit;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  String? _message;

  // dispose() içinde `ref` kullanılamadığı için baştan alınır.
  late final VoiceRecorder _recorder = ref.read(voiceRecorderProvider);

  @override
  void initState() {
    super.initState();
    _recorder;
  }

  /// Parmak hâlâ düğmede mi? Kayıt başlatma beklerken bırakılırsa
  /// (veya izin penceresi araya girerse) kayıt açık kalmasın.
  bool _held = false;

  Future<void> _down() async {
    _held = true;
    await _start();
    if (!_held) await _finish();
  }

  Future<void> _up() async {
    _held = false;
    await _finish();
  }

  Future<void> _start() async {
    if (_state != _PttState.idle) return;
    if (!await _recorder.hasPermission()) {
      setState(
        () => _message = 'Mikrofon izni gerekiyor (Ayarlar → Otizm Destek).',
      );
      return;
    }
    // İzin penceresi açıldıysa parmak çoktan kalkmıştır: yeniden bassın.
    if (!_held) return;
    await _recorder.start();
    if (!mounted) return;
    setState(() {
      _state = _PttState.recording;
      _elapsed = Duration.zero;
      _message = null;
    });
    if (!MediaQuery.of(context).disableAnimations) _pulse.repeat();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
    });
    _limit = Timer(VoiceMessage.maxDuration, _finish);
  }

  Future<void> _finish() async {
    if (_state != _PttState.recording) return;
    _limit?.cancel();
    _ticker?.cancel();
    _pulse.stop();
    _pulse.reset();
    setState(() => _state = _PttState.sending);
    final clip = await _recorder.stop();
    if (clip == null) {
      if (mounted) {
        setState(() {
          _state = _PttState.idle;
          _message = 'Konuşmak için düğmeyi basılı tut.';
        });
      }
      return;
    }
    await widget.onRecorded(clip);
    if (mounted) setState(() => _state = _PttState.idle);
  }

  @override
  void dispose() {
    _limit?.cancel();
    _ticker?.cancel();
    _pulse.dispose();
    if (_state == _PttState.recording) _recorder.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recording = _state == _PttState.recording;
    final label = switch (_state) {
      _PttState.idle => widget.idleLabel,
      _PttState.recording => 'Dinliyorum… ${TimeFormat.clock(_elapsed)}',
      _PttState.sending => 'Gönderiliyor…',
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: widget.idleLabel,
          child: Listener(
            onPointerDown: (_) => _down(),
            onPointerUp: (_) => _up(),
            onPointerCancel: (_) => _up(),
            child: SizedBox.square(
              dimension: widget.size * 1.5,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, child) => Stack(
                  alignment: Alignment.center,
                  children: [
                    if (recording)
                      Container(
                        width: widget.size * (1 + 0.45 * _pulse.value),
                        height: widget.size * (1 + 0.45 * _pulse.value),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.activeColor.withValues(
                            alpha: 0.35 * (1 - _pulse.value),
                          ),
                        ),
                      ),
                    child!,
                  ],
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: recording ? widget.size * 1.08 : widget.size,
                  height: recording ? widget.size * 1.08 : widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: recording ? widget.activeColor : widget.color,
                    boxShadow: [
                      BoxShadow(
                        color: widget.activeColor.withValues(alpha: 0.3),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: _state == _PttState.sending
                      ? const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : Icon(
                          recording
                              ? Icons.graphic_eq_rounded
                              : Icons.mic_rounded,
                          color: Colors.white,
                          size: widget.size * 0.42,
                        ),
                ),
              ),
            ),
          ),
        ),
        Text(label, style: widget.labelStyle, textAlign: TextAlign.center),
        if (_message != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(_message!, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}

/// Bir telsiz mesajı: oynat düğmesi, süre ve gönderen.
class VoiceMessageBubble extends StatelessWidget {
  const VoiceMessageBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.senderName,
    required this.onPlay,
    required this.bubbleColor,
    required this.accentColor,
    this.playing = false,
  });

  final VoiceMessage message;

  /// Bu cihazdan gönderilen mesajlar sağda durur.
  final bool mine;
  final String senderName;
  final VoidCallback onPlay;
  final Color bubbleColor;
  final Color accentColor;
  final bool playing;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final unheard = !mine && !message.heard;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 300),
        margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        padding: const EdgeInsets.all(AppSpacing.sm + 2),
        decoration: BoxDecoration(
          color: bubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppRadius.lg),
            topRight: const Radius.circular(AppRadius.lg),
            bottomLeft: Radius.circular(mine ? AppRadius.lg : AppSpacing.xs),
            bottomRight: Radius.circular(mine ? AppSpacing.xs : AppRadius.lg),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: accentColor,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPlay,
                child: SizedBox.square(
                  dimension: 48,
                  child: Icon(
                    playing
                        ? Icons.graphic_eq_rounded
                        : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    senderName,
                    style: text.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '${TimeFormat.clock(message.duration)} · '
                    '${TimeFormat.hourMinute(message.createdAt)}'
                    '${mine && message.heard ? ' · dinlendi' : ''}',
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
            if (unheard) ...[
              const SizedBox(width: AppSpacing.sm),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
