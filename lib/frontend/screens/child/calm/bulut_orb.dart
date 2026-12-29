import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/logic/companion_brain.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/bulut_character.dart';

/// Bulut'un o an ne yaptığı; ışık halkaları buna göre hareket eder.
enum OrbMode {
  /// Konuşuyor: halkalar yumuşakça dalgalanır, ağzı oynar.
  speaking,

  /// Dinliyor: halkalar çocuğun sesiyle büyür.
  listening,

  /// Bekliyor: neredeyse durgun.
  waiting,

  /// Birlikte nefes: [BulutOrb.breath] adımına göre büyür, küçülür.
  breathing,

  /// Susuyor: kendi kendine yavaşça nefes alır.
  resting,
}

/// Çocukla konuşan Bulut: çevresinde yavaşça dalgalanan ışık halkaları.
///
/// Hareketler yavaştır, hiçbir şey yanıp sönmez. Ebeveyn animasyonları
/// kapattıysa halkalar ve Bulut durur; ne yaptığı yazıdan anlaşılır.
class BulutOrb extends StatelessWidget {
  const BulutOrb({
    super.key,
    required this.clock,
    required this.voice,
    required this.mode,
    this.breath,
    this.picture,
  });

  /// Bir nefes döngüsü (al ve ver) boyunca 0'dan 1'e ilerler.
  final Animation<double> clock;

  /// Çocuğun sesinin yüksekliği (0–1).
  final ValueListenable<double> voice;
  final OrbMode mode;
  final BreathStep? breath;

  /// Anlatılan şeyin resmi (emoji).
  final String? picture;

  /// Dinlenirken nefesin durumu: 0 = küçük (verdi), 1 = büyük (aldı).
  static double restingBreath(double clock) =>
      (1 - math.cos(2 * math.pi * clock)) / 2;

  static bool isInhaling(double clock) => clock < 0.5;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return LayoutBuilder(
      builder: (context, box) {
        final size = math.min(box.maxWidth, math.min(box.maxHeight, 320.0));
        return Center(
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: AnimatedScale(
                    scale: switch (breath?.phase) {
                      BreathPhase.inhale => 1,
                      BreathPhase.exhale => 0.72,
                      _ => 0.86,
                    },
                    duration: still
                        ? Duration.zero
                        : breath?.duration ?? const Duration(milliseconds: 600),
                    curve: Curves.easeInOut,
                    child: RepaintBoundary(
                      child: _Living(
                        clock: clock,
                        voice: voice,
                        mode: mode,
                        still: still,
                        size: size,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.topRight,
                  child: ExcludeSemantics(
                    child: AnimatedSwitcher(
                      duration: Duration(milliseconds: still ? 0 : 800),
                      child: Text(
                        picture ?? '',
                        key: ValueKey(picture),
                        style: TextStyle(fontSize: size * 0.2),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Living extends StatefulWidget {
  const _Living({
    required this.clock,
    required this.voice,
    required this.mode,
    required this.still,
    required this.size,
  });

  final Animation<double> clock;
  final ValueListenable<double> voice;
  final OrbMode mode;
  final bool still;
  final double size;

  @override
  State<_Living> createState() => _LivingState();
}

class _LivingState extends State<_Living> {
  /// Halkaların canlılığı. Hedefe yavaşça yaklaşır; ani sıçrama olmaz.
  double _energy = 0;

  double _target(double t) => switch (widget.mode) {
    OrbMode.speaking => 0.6 + 0.2 * math.sin(2 * math.pi * 3 * t),
    OrbMode.listening => 0.2 + 0.8 * widget.voice.value,
    OrbMode.waiting => 0.15,
    OrbMode.breathing || OrbMode.resting => 0.05,
  };

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.clock,
      builder: (context, _) {
        final t = widget.still ? 0.0 : widget.clock.value;
        final target = widget.still ? 0.15 : _target(t);
        _energy = widget.still ? target : lerpDouble(_energy, target, 0.08)!;
        final resting = widget.mode == OrbMode.resting && !widget.still;
        final talking = widget.mode == OrbMode.speaking && !widget.still;
        return Transform.scale(
          scale: resting ? 0.85 + 0.15 * BulutOrb.restingBreath(t) : 1,
          child: CustomPaint(
            painter: _GlowPainter(t: t, energy: _energy),
            child: Center(
              child: BulutCharacter(
                size: widget.size * 0.52,
                face: switch (widget.mode) {
                  OrbMode.listening => BulutFace.listening,
                  OrbMode.breathing || OrbMode.resting => BulutFace.calm,
                  _ => BulutFace.happy,
                },
                mouthOpen: talking
                    ? (1 - math.cos(2 * math.pi * _syllables * t)) / 2
                    : 0,
              ),
            ),
          ),
        );
      },
    );
  }

  /// Bir döngüde ağzın kaç kez açıldığı (saniyede iki).
  static final _syllables = ChildUi.breathHalfCycle.inSeconds * 4;
}

/// Üst üste binen yumuşak ışık yaprakları. Her biri merkezin çevresinde
/// farklı yönde yavaşça döner ve kenarı dalgalanır; canlılık arttıkça açılır.
/// Döngü sonunda başladığı yere döndüğü için kesinti görünmez.
class _GlowPainter extends CustomPainter {
  const _GlowPainter({required this.t, required this.energy});

  /// Döngünün neresinde (0–1).
  final double t;
  final double energy;

  static const _points = 72;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final turn = 2 * math.pi * t;
    final spread = radius * (0.1 + 0.12 * energy);
    final wave = 0.04 + 0.1 * energy;

    for (final (i, color) in AppColors.glow.indexed) {
      final direction = i.isEven ? 1 : -1;
      final place = math.pi / 2 * i + turn * direction;
      final petal = center + Offset(math.cos(place), math.sin(place)) * spread;
      final path = Path();
      for (var step = 0; step <= _points; step++) {
        final angle = 2 * math.pi * step / _points;
        final ripple =
            0.6 * math.sin(2 * angle + turn * direction + i * 2) +
            0.4 * math.sin(3 * angle - 2 * turn * direction + i);
        final r = radius * 0.68 * (1 + wave * ripple);
        final point = petal + Offset(math.cos(angle), math.sin(angle)) * r;
        step == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path..close(),
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.035),
      );
    }

    // Bulut'un arkası aydınlık kalsın, yüzü net görünsün.
    final light = Rect.fromCircle(center: center, radius: radius * 0.62);
    canvas.drawOval(
      light,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white,
            Colors.white.withValues(alpha: 0.8),
            Colors.white.withValues(alpha: 0),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(light),
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.t != t || old.energy != energy;
}
