import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Face ID / Touch ID ile ebeveyn doğrulaması.
abstract class BiometricAuth {
  /// Cihazda biyometri var ve kayıtlı mı?
  Future<bool> isAvailable();

  /// Kullanıcı doğrulanırsa `true`; iptal, hata veya eşleşmeme `false`.
  Future<bool> authenticate(String reason);
}

class DeviceBiometricAuth implements BiometricAuth {
  final _auth = LocalAuthentication();

  @override
  Future<bool> isAvailable() async {
    try {
      return await _auth.isDeviceSupported() &&
          await _auth.canCheckBiometrics &&
          (await _auth.getAvailableBiometrics()).isNotEmpty;
    } on Exception {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on Exception {
      return false;
    }
  }
}

/// Testler için ayarlanabilir sahte doğrulama.
class FakeBiometricAuth implements BiometricAuth {
  FakeBiometricAuth({this.available = true, this.succeeds = true});

  bool available;
  bool succeeds;
  int attempts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    attempts++;
    return available && succeeds;
  }
}

final biometricAuthProvider = Provider<BiometricAuth>(
  (ref) => DeviceBiometricAuth(),
);
