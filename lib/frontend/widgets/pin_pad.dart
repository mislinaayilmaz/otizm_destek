import 'package:flutter/material.dart';

import 'package:otizm_destek/backend/config/app_config.dart';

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
    final colors = Theme.of(context).colorScheme;

    Widget key(String digit) => _PinKey(
      onPressed: () => _press(digit),
      child: Text(digit, style: const TextStyle(fontSize: 24)),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < AppConfig.pinLength; i++)
              Container(
                margin: const EdgeInsets.all(8),
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < _pin.length ? colors.primary : null,
                  border: Border.all(color: colors.primary, width: 2),
                ),
              ),
          ],
        ),
        SizedBox(
          height: 24,
          child: widget.errorText == null
              ? null
              : Text(widget.errorText!, style: TextStyle(color: colors.error)),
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
            const SizedBox(width: 72, height: 72),
            key('0'),
            _PinKey(
              onPressed: _backspace,
              child: const Icon(Icons.backspace_outlined),
            ),
          ],
        ),
      ],
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.onPressed, required this.child});

  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        width: 64,
        height: 64,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            shape: const CircleBorder(),
            padding: EdgeInsets.zero,
          ),
          child: child,
        ),
      ),
    );
  }
}
