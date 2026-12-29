import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/models/walkie.dart';
import 'package:otizm_destek/backend/repositories/repository_providers.dart';
import 'package:otizm_destek/backend/services/walkie_service.dart';

/// Telsiz ekranı açık olduğu sürece kanalda kalır: açılınca katılır,
/// kapanınca ayrılır. Çocuk değişirse `key: ValueKey(childId)` verin.
class LiveWalkie extends ConsumerStatefulWidget {
  const LiveWalkie({
    super.key,
    required this.childId,
    required this.role,
    required this.builder,
  });

  final String childId;
  final WalkieRole role;
  final Widget Function(
    BuildContext context,
    WalkieState state,
    WalkieLink link,
  )
  builder;

  @override
  ConsumerState<LiveWalkie> createState() => _LiveWalkieState();
}

class _LiveWalkieState extends ConsumerState<LiveWalkie> {
  late final WalkieLink _link = ref
      .read(walkieServiceProvider)
      .open(widget.childId, widget.role);
  StreamSubscription<WalkieState>? _sub;

  /// Bu süre içinde bağlanamazsa ekran "Bağlanıyor"da takılı kalmaz.
  static const _connectTimeout = Duration(seconds: 20);
  Timer? _connectTimer;
  bool _timedOut = false;

  bool get _connecting =>
      _link.state.status == WalkieStatus.joining ||
      _link.state.status == WalkieStatus.connecting;

  @override
  void initState() {
    super.initState();
    _sub = _link.states.listen((_) => _onState());
    _onState();
    _link.join();
  }

  @override
  void dispose() {
    _connectTimer?.cancel();
    _sub?.cancel();
    _link.leave();
    super.dispose();
  }

  void _onState() {
    if (_connecting) {
      _connectTimer ??= Timer(
        _connectTimeout,
        () => setState(() => _timedOut = true),
      );
    } else {
      _connectTimer?.cancel();
      _connectTimer = null;
      _timedOut = false;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = _link.state;
    return widget.builder(
      context,
      _timedOut ? state.copyWith(status: WalkieStatus.unavailable) : state,
      _link,
    );
  }
}

/// Canlı telsizin bas-konuş düğmesi: basılı tutulduğu sürece mikrofon açık.
///
/// Başlatma beklerken parmak kalkarsa mikrofon hemen kapatılır; böylece
/// kısa dokunuşlarda "açık kalan" mikrofon olmaz.
class LiveTalkButton extends StatefulWidget {
  const LiveTalkButton({
    super.key,
    required this.link,
    required this.state,
    required this.color,
    required this.activeColor,
    required this.labels,
    this.size = 120,
    this.labelStyle,
  });

  final WalkieLink link;
  final WalkieState state;
  final Color color;
  final Color activeColor;
  final WalkieLabels labels;
  final double size;
  final TextStyle? labelStyle;

  @override
  State<LiveTalkButton> createState() => _LiveTalkButtonState();
}

/// Ekrana göre (ebeveyn / çocuk dili) düğme yazıları.
class WalkieLabels {
  const WalkieLabels({
    required this.waiting,
    required this.peerTalking,
    this.idle = 'Basılı tut ve konuş',
    this.talking = 'Konuşuyorsun… bırakınca biter',
    this.joining = 'Telsiz açılıyor…',
    this.connecting = 'Bağlanıyor…',
    this.unavailable = 'Bağlantı kurulamadı',
    this.noMicrophone =
        'Mikrofon izni yok · yalnızca dinleyebilirsin '
        '(Ayarlar → Otizm Destek → Mikrofon)',
  });

  final String waiting;
  final String peerTalking;
  final String idle;
  final String talking;
  final String joining;
  final String connecting;
  final String unavailable;
  final String noMicrophone;
}

class _LiveTalkButtonState extends State<LiveTalkButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _held = false;
  String? _hint;

  @override
  void didUpdateWidget(LiveTalkButton old) {
    super.didUpdateWidget(old);
    final active = widget.state.talking || widget.state.peerTalking;
    if (active && !_pulse.isAnimating) {
      if (!MediaQuery.of(context).disableAnimations) _pulse.repeat();
    } else if (!active && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..reset();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _down() async {
    _held = true;
    final refusal = await widget.link.startTalking();
    if (!mounted) return;
    if (refusal != null) {
      setState(
        () => _hint = switch (refusal) {
          TalkRefusal.peerTalking => widget.labels.peerTalking,
          TalkRefusal.noMicrophone => widget.labels.noMicrophone,
          TalkRefusal.notConnected => _statusLabel(),
        },
      );
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() => _hint = null);
    if (!_held) await widget.link.stopTalking();
  }

  Future<void> _up() async {
    if (!_held) return;
    _held = false;
    if (widget.state.talking) HapticFeedback.lightImpact();
    await widget.link.stopTalking();
  }

  String _statusLabel() {
    final s = widget.state;
    if (s.talking) return widget.labels.talking;
    if (s.peerTalking) return widget.labels.peerTalking;
    return switch (s.status) {
      WalkieStatus.joining => widget.labels.joining,
      WalkieStatus.waitingForPeer => widget.labels.waiting,
      WalkieStatus.connecting => widget.labels.connecting,
      WalkieStatus.unavailable => widget.labels.unavailable,
      WalkieStatus.connected =>
        s.microphoneAllowed ? widget.labels.idle : widget.labels.noMicrophone,
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final talking = s.talking;
    final listening = s.peerTalking;
    final enabled = s.canTalk || talking;
    final ringColor = listening ? widget.color : widget.activeColor;
    final hint = _hint;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          enabled: enabled,
          label: 'Bas-konuş düğmesi',
          hint: _statusLabel(),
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
                    if (talking || listening)
                      Container(
                        width: widget.size * (1 + 0.45 * _pulse.value),
                        height: widget.size * (1 + 0.45 * _pulse.value),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: ringColor.withValues(
                            alpha: 0.35 * (1 - _pulse.value),
                          ),
                        ),
                      ),
                    child!,
                  ],
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: talking ? widget.size * 1.08 : widget.size,
                  height: talking ? widget.size * 1.08 : widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: talking
                        ? widget.activeColor
                        : enabled || listening
                        ? widget.color
                        : widget.color.withValues(alpha: 0.4),
                    boxShadow: [
                      if (enabled)
                        BoxShadow(
                          color: widget.activeColor.withValues(alpha: 0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                    ],
                  ),
                  child: Icon(
                    talking
                        ? Icons.graphic_eq_rounded
                        : listening
                        ? Icons.volume_up_rounded
                        : Icons.mic_rounded,
                    color: Colors.white,
                    size: widget.size * 0.42,
                  ),
                ),
              ),
            ),
          ),
        ),
        Text(
          _statusLabel(),
          style: widget.labelStyle,
          textAlign: TextAlign.center,
        ),
        if (hint != null && hint != _statusLabel()) ...[
          const SizedBox(height: 4),
          Text(hint, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}
