import 'package:flutter/material.dart';

/// Bas-konuş düğmesinin çizimi: mikrofon dairesi ve konuşma sırasında dışa
/// yayılan halka. Basma davranışını kullanan bileşen ekler.
class TalkButtonFace extends StatelessWidget {
  const TalkButtonFace({
    super.key,
    required this.pulse,
    required this.size,
    required this.color,
    required this.shadowColor,
    required this.child,
    this.ringColor,
    this.pressed = false,
  });

  /// Halkanın 0–1 arasındaki yayılması.
  final Animation<double> pulse;
  final double size;
  final Color color;

  /// `null` ise gölge yoktur (düğme kullanılamıyor).
  final Color? shadowColor;

  /// `null` ise halka çizilmez.
  final Color? ringColor;
  final bool pressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ring = ringColor;
    final shadow = shadowColor;
    final diameter = pressed ? size * 1.08 : size;
    return SizedBox.square(
      dimension: size * 1.5,
      child: AnimatedBuilder(
        animation: pulse,
        builder: (_, button) => Stack(
          alignment: Alignment.center,
          children: [
            if (ring != null)
              Container(
                width: size * (1 + 0.45 * pulse.value),
                height: size * (1 + 0.45 * pulse.value),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ring.withValues(alpha: 0.35 * (1 - pulse.value)),
                ),
              ),
            button!,
          ],
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              if (shadow != null)
                BoxShadow(
                  color: shadow.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
