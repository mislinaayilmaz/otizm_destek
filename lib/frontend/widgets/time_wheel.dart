import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'primary_button.dart';

/// Saati kaydırılan tekerlekten seçtirir; klavye açılmaz.
/// Sonuç "08:30" biçimindedir, vazgeçilirse `null`.
Future<String?> pickTime(BuildContext context, {String? initial}) =>
    showModalBottomSheet<String>(
      context: context,
      builder: (_) => _TimeWheel(initial: initial),
    );

class _TimeWheel extends StatefulWidget {
  const _TimeWheel({this.initial});

  final String? initial;

  @override
  State<_TimeWheel> createState() => _TimeWheelState();
}

class _TimeWheelState extends State<_TimeWheel> {
  late DateTime _time = _start();

  DateTime _start() {
    final now = DateTime.now();
    final parts = (widget.initial ?? '').split(':').map(int.tryParse).toList();
    final [hour, minute] = parts.length == 2 && !parts.contains(null)
        ? parts.cast<int>()
        : [now.hour, 0];
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  static String _twoDigits(int n) => '$n'.padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return SafeArea(
      child: Padding(
        padding: AppSpacing.page,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              strings.pickTime,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(
              height: 200,
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.time,
                use24hFormat: true,
                initialDateTime: _time,
                onDateTimeChanged: (time) => _time = time,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: strings.done,
              onPressed: () => Navigator.of(context)
                  .pop('${_twoDigits(_time.hour)}:${_twoDigits(_time.minute)}'),
            ),
          ],
        ),
      ),
    );
  }
}
