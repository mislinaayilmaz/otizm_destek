import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Telefonun şifreli bölmesi (iOS Anahtar Zinciri). PIN gibi gizli bilgiler
/// burada durur; yedeğe ve başka telefona geçmez.
abstract class SecretStore {
  Future<String?> read(String key);

  /// [value] `null` ise kayıt silinir.
  Future<void> write(String key, String? value);
}

class DeviceSecretStore implements SecretStore {
  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String? value) =>
      _storage.write(key: key, value: value);
}

/// Testler için: bellekte tutar.
class FakeSecretStore implements SecretStore {
  FakeSecretStore([Map<String, String>? values]) : values = {...?values};

  final Map<String, String> values;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String? value) async =>
      value == null ? values.remove(key) : values[key] = value;
}

final secretStoreProvider = Provider<SecretStore>((ref) => DeviceSecretStore());
