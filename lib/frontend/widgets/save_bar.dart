import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'confirm_dialog.dart';
import 'error_text.dart';
import 'primary_button.dart';

/// Düzenleme ekranlarının altındaki Kaydet çubuğu: hep görünür, yalnızca
/// kaydedilecek bir şey varsa ([onSave] verilince) açılır.
class SaveBar extends StatelessWidget {
  const SaveBar({
    super.key,
    required this.onSave,
    required this.loading,
    this.label,
    this.error,
    this.note,
  });

  final VoidCallback? onSave;
  final bool loading;

  /// Verilmezse "Kaydet".
  final String? label;
  final String? error;

  /// Düğmenin üstünde kısa açıklama (ör. "Değişiklik yok").
  final String? note;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.all(AppSpacing.md),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (error != null) ...[
          ErrorText(error),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (note case final note?) ...[
          Text(
            note,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        PrimaryButton(
          label: label ?? context.strings.save,
          loading: loading,
          onPressed: onSave,
        ),
      ],
    ),
  );
}

/// Kaydedilmemiş değişiklik varken geri gidilirse sorar.
class UnsavedGuard extends StatelessWidget {
  const UnsavedGuard({super.key, required this.changed, required this.child});

  final bool changed;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !changed,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      final strings = context.strings;
      final leave = await showConfirmDialog(
        context,
        title: strings.leaveTitle,
        message: strings.leaveMessage,
        confirmLabel: strings.leaveConfirm,
        cancelLabel: strings.leaveStay,
        destructive: true,
      );
      if (leave && context.mounted) Navigator.of(context).pop();
    },
    child: child,
  );
}
