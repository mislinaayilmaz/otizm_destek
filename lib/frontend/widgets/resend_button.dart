import 'dart:async';

import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';

/// "Tekrar gönder": [availableAt] gelene kadar geri sayar.
class ResendButton extends StatefulWidget {
  const ResendButton({
    super.key,
    required this.availableAt,
    required this.onPressed,
  });

  final DateTime availableAt;

  /// `null` ise (işlem sürerken) basılamaz.
  final VoidCallback? onPressed;

  @override
  State<ResendButton> createState() => _ResendButtonState();
}

class _ResendButtonState extends State<ResendButton> {
  late final Timer _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wait = widget.availableAt.difference(DateTime.now());
    final ready = wait <= Duration.zero;
    return TextButton(
      onPressed: ready ? widget.onPressed : null,
      child: Text(
        ready
            ? context.strings.resend
            : context.strings.resendIn(
                TimeFormat.clock(wait + const Duration(seconds: 1)),
              ),
      ),
    );
  }
}
