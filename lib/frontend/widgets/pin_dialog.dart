import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/state/parent_pin.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'account_confirm_dialog.dart';
import 'pin_entry.dart';

/// Ebeveyn PIN'ini sorar; doğruysa `true` döner. PIN hiç belirlenmemişse
/// ebeveyn hesabı sorulur.
///
/// Çocuk modundan çıkış gibi çocuğun yanlışlıkla yapmaması gereken
/// işlemlerden önce çağrılır.
Future<bool> showParentPinDialog(BuildContext context, WidgetRef ref) async {
  final isSet = await ref.read(parentPinProvider).isSet();
  if (!context.mounted) return false;
  if (!isSet) return confirmAccount(context);

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.strings.parentPin, textAlign: TextAlign.center),
      scrollable: true,
      content: PinEntry(
        onCorrect: () => Navigator.of(context).pop(true),
        onForgot: () => Navigator.of(context).pop(true),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.strings.cancel),
        ),
      ],
    ),
  );
  return result ?? false;
}
