import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/config/app_config.dart';
import 'package:otizm_destek/backend/local/local_storage.dart';

import 'pin_pad.dart';

/// Ebeveyn PIN'ini sorar; doğruysa `true` döner.
///
/// Çocuk modundan çıkış gibi çocuğun yanlışlıkla yapmaması gereken
/// işlemlerden önce çağrılır.
Future<bool> showParentPinDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (_) => const _ParentPinDialog(),
  );
  return result ?? false;
}

class _ParentPinDialog extends ConsumerStatefulWidget {
  const _ParentPinDialog();

  @override
  ConsumerState<_ParentPinDialog> createState() => _ParentPinDialogState();
}

class _ParentPinDialogState extends ConsumerState<_ParentPinDialog> {
  String? _error;

  void _check(String pin) {
    if (pin == ref.read(localStorageProvider).parentPin) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _error = 'PIN yanlış, tekrar deneyin.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final usesDefaultPin =
        ref.read(localStorageProvider).parentPin == AppConfig.defaultParentPin;

    return AlertDialog(
      title: const Text('Ebeveyn PIN\'i', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PinPad(onCompleted: _check, errorText: _error),
          // PIN hiç değiştirilmediyse ebeveyn takılıp kalmasın.
          if (usesDefaultPin)
            Text(
              'Varsayılan PIN: ${AppConfig.defaultParentPin} '
              '(Ayarlar\'dan değiştirebilirsiniz)',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Vazgeç'),
        ),
      ],
    );
  }
}
