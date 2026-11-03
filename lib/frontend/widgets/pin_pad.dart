import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/config/app_config.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';

/// Rakam tuşları ve dolan noktalarla PIN girişi.
class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.onCompleted, this.errorText});

  /// PIN tamamlanınca çağrılır; dönüşte giriş temizlenir.
  final ValueChanged<String> onCompleted;
  final String? errorText;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';

  void _press(String digit) {
    if (_pin.length >= AppConfig.pinLength) return;
    setState(() => _pin += digit);
    if (_pin.length == AppConfig.pinLength) {
      final completed = _pin;
      setState(() => _pin = '');
      widget.onCompleted(completed);
    }
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    Widget key(String digit) => _PinKey(
      onPressed: () => _press(digit),
      child: Text(
        digit,
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w500),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < AppConfig.pinLength; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.all(AppSpacing.sm),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _pin.length ? AppColors.primary : AppColors.border,
                ),
              ),
          ],
        ),
        SizedBox(
          height: 28,
          child: Center(
            child: widget.errorText == null
                ? null
                : Text(
                    widget.errorText!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
          ),
        ),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [for (final d in row) key(d)],
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(width: 80, height: 80),
            key('0'),
            _PinKey(
              onPressed: _backspace,
              color: Colors.transparent,
              child: const Icon(Icons.backspace_outlined),
            ),
          ],
        ),
      ],
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({
    required this.onPressed,
    required this.child,
    this.color = AppColors.surfaceMuted,
  });

  final VoidCallback onPressed;
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Material(
        color: color,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox.square(dimension: 64, child: Center(child: child)),
        ),
      ),
    );
  }
}
