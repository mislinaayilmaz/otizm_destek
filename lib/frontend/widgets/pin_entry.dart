import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/pin_rules.dart';
import 'package:otizm_destek/backend/state/parent_pin.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'account_confirm_dialog.dart';
import 'pin_pad.dart';

/// Kayıtlı PIN'i sorar. Çok yanlış denenirse bir süre bekletir.
class PinEntry extends ConsumerStatefulWidget {
  const PinEntry({super.key, required this.onCorrect, required this.onForgot});

  final VoidCallback onCorrect;

  /// "PIN'imi unuttum" ile ebeveyn hesabı doğrulandı; eski PIN silinmiştir.
  final VoidCallback onForgot;

  @override
  ConsumerState<PinEntry> createState() => _PinEntryState();
}

class _PinEntryState extends ConsumerState<PinEntry> {
  String? _error;
  Timer? _waitTimer;

  ParentPin get _pin => ref.read(parentPinProvider);

  @override
  void initState() {
    super.initState();
    _pin.waitUntil().then(_showWait);
  }

  @override
  void dispose() {
    _waitTimer?.cancel();
    super.dispose();
  }

  void _showWait(DateTime? until) {
    if (until == null || !mounted) return;
    setState(
      () => _error = context.strings.pinWait(TimeFormat.hourMinute(until)),
    );
    _waitTimer?.cancel();
    _waitTimer = Timer(
      until.difference(DateTime.now()),
      () => setState(() => _error = null),
    );
  }

  Future<void> _check(String entered) async {
    final result = await _pin.check(entered);
    if (!mounted) return;
    if (result.ok) {
      widget.onCorrect();
    } else if (result.waitUntil != null) {
      _showWait(result.waitUntil);
    } else {
      setState(() => _error = context.strings.pinWrong);
    }
  }

  Future<void> _forgot() async {
    if (await confirmAccount(context) && mounted) widget.onForgot();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PinPad(onCompleted: _check, errorText: _error),
        TextButton(onPressed: _forgot, child: Text(context.strings.pinForgot)),
      ],
    );
  }
}

/// Yeni PIN belirler: iki kez aynı girilince kaydeder.
class NewPinEntry extends ConsumerStatefulWidget {
  const NewPinEntry({super.key, this.title, required this.onSaved});

  final String? title;
  final VoidCallback onSaved;

  @override
  ConsumerState<NewPinEntry> createState() => _NewPinEntryState();
}

class _NewPinEntryState extends ConsumerState<NewPinEntry> {
  String? _first;
  String? _error;

  Future<void> _onPin(String entered) async {
    final first = _first;
    if (first == null) {
      final easy = PinRules.isEasy(entered);
      setState(() {
        _error = easy ? context.strings.pinEasy : null;
        if (!easy) _first = entered;
      });
    } else if (entered != first) {
      setState(() {
        _first = null;
        _error = context.strings.pinsDiffer;
      });
    } else {
      await ref.read(parentPinProvider).set(entered);
      if (mounted) widget.onSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          _first == null
              ? widget.title ?? context.strings.pinSet
              : context.strings.pinRepeat,
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        PinPad(onCompleted: _onPin, errorText: _error),
      ],
    );
  }
}
