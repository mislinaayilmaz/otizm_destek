import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:otizm_destek/frontend/utils/strings.dart';

/// Kod gibi başka yere taşınacak bir metni panoya kopyalar ve kısa süre
/// "Kopyalandı" yazar.
class CopyButton extends StatefulWidget {
  const CopyButton({super.key, required this.text});

  final String text;

  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> {
  static const _feedback = Duration(seconds: 3);

  Timer? _reset;
  bool _copied = false;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(_feedback, () => setState(() => _copied = false));
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: _copy,
    icon: Icon(_copied ? Icons.check_rounded : Icons.copy_rounded),
    label: Semantics(
      liveRegion: true,
      child: Text(_copied ? context.strings.copied : context.strings.copy),
    ),
  );
}
