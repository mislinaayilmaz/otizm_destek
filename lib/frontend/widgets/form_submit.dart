import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/utils/strings.dart';

/// Formların ortak davranışı: işlem sürerken [loading], olmazsa [error].
mixin FormSubmit<T extends StatefulWidget> on State<T> {
  /// Veritabanı yazması internet yokken hiç bitmez; bu kadar beklenir.
  static const _patience = Duration(seconds: 15);

  bool loading = false;
  String? error;

  void showError(String message) => setState(() => error = message);

  /// [action] hata metnini, başarılıysa `null` döner. Sonuç: başarılı mı?
  Future<bool> submit(Future<String?> Function() action) async {
    setState(() {
      loading = true;
      error = null;
    });
    final message = await action();
    if (!mounted) return false;
    setState(() {
      loading = false;
      error = message;
    });
    return message == null;
  }

  /// Veritabanına yazar; yazılamazsa [failure] gösterilir.
  Future<bool> save(Future<void> Function() action, {String? failure}) {
    final message = failure ?? context.strings.saveFailed;
    return submit(() async {
      try {
        await action().timeout(_patience);
        return null;
      } on Exception catch (e) {
        debugPrint('Kaydedilemedi: $e');
        return message;
      }
    });
  }
}
