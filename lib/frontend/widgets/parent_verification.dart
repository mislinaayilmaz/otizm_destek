import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/services/biometric_service.dart';

import 'package:otizm_destek/frontend/utils/strings.dart';

import 'pin_dialog.dart';

/// Ebeveyn olduğunu doğrular: önce Face ID, olmazsa (kapalı, cihazda yok,
/// iptal edildi) PIN. Doğrulanırsa `true`.
///
/// Çocuğun kendi telefonunda kayıtlı yüz çocuğun olabilir; orada Face ID hiç
/// kullanılmaz.
///
/// Çocuk modundan ebeveyn moduna geçişte ve ebeveyn alanının kilidini açarken
/// kullanılır.
Future<bool> verifyParent(BuildContext context, WidgetRef ref) async {
  final reason = context.strings.parentAreaReason;
  final biometric = ref.read(biometricAuthProvider);
  final storage = ref.read(localStorageProvider);
  if (!storage.isChildsOwnPhone &&
      storage.biometricEnabled &&
      await biometric.isAvailable() &&
      await biometric.authenticate(reason)) {
    return true;
  }
  if (!context.mounted) return false;
  return showParentPinDialog(context, ref);
}
