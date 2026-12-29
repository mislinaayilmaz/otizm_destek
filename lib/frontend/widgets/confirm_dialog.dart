import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// "Emin misiniz?" onayı; kullanıcı onaylarsa `true`.
///
/// Geri alınamayan veya oturumu kapatan işlemlerden (çıkış yap, cihaz türünü
/// değiştir) önce sorulur. [destructive] ise onay düğmesi kırmızıdır.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel ?? context.strings.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            backgroundColor: destructive ? AppColors.danger : null,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Yalnızca [context]'in içinde bulunduğu pencereyi kapatır. Kendiliğinden
/// kapanan pencerelerde `pop` yerine kullanılır: üstte başka bir pencere açık
/// olabilir ve `pop` onu kapatır.
void closeDialog(BuildContext context) {
  final route = ModalRoute.of(context);
  if (route != null) Navigator.of(context).removeRoute(route);
}
