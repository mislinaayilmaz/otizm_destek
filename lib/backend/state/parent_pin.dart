import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/logic/pin_rules.dart';
import 'package:otizm_destek/backend/models/device_mode.dart';
import 'package:otizm_destek/backend/services/secret_store.dart';

import 'auth_controller.dart';
import 'device_mode_controller.dart';

/// Bir PIN denemesinin sonucu. [waitUntil] doluysa o saate kadar yeni deneme
/// kabul edilmez.
typedef PinCheck = ({bool ok, DateTime? waitUntil});

/// Ebeveyn alanının PIN'i.
///
/// Her hesabın bu telefonda kendi PIN'i vardır; hazır (herkeste aynı) PIN
/// yoktur. Çocuğun kendi telefonunda, çocuk modundan çıkış için hesaptan
/// bağımsız, cihaza ait bir PIN kullanılır.
class ParentPin {
  ParentPin(this._ref);

  final Ref _ref;

  SecretStore get _secrets => _ref.read(secretStoreProvider);
  DateTime get _now => _ref.read(pinClockProvider)();

  String get _owner {
    final childOwnPhone =
        _ref.read(deviceModeProvider) != DeviceMode.parent &&
        _ref.read(localStorageProvider).isChildsOwnPhone;
    final account = _ref.read(authControllerProvider)?.id;
    return childOwnPhone || account == null ? 'cihaz' : account;
  }

  String get _pinKey => 'parent_pin_$_owner';
  String get _failuresKey => 'parent_pin_failures_$_owner';

  Future<bool> isSet() async => await _read() != null;

  Future<void> set(String pin) async {
    await _secrets.write(_pinKey, pin);
    await _secrets.write(_failuresKey, null);
  }

  Future<void> clear() async {
    await _secrets.write(_pinKey, null);
    await _secrets.write(_failuresKey, null);
  }

  /// Yanlış denemeler yüzünden beklenmesi gerekiyorsa ne zamana kadar?
  Future<DateTime?> waitUntil() async {
    final (_, until) = await _failures();
    return until != null && until.isAfter(_now) ? until : null;
  }

  Future<PinCheck> check(String pin) async {
    final waiting = await waitUntil();
    if (waiting != null) return (ok: false, waitUntil: waiting);

    final saved = await _read();
    if (saved != null && pin == saved) {
      await _secrets.write(_failuresKey, null);
      return (ok: true, waitUntil: null);
    }
    final (count, _) = await _failures();
    final wait = PinRules.waitAfter(count + 1);
    final until = wait == Duration.zero ? null : _now.add(wait);
    await _secrets.write(
      _failuresKey,
      '${count + 1}|${until?.millisecondsSinceEpoch ?? ''}',
    );
    return (ok: false, waitUntil: until);
  }

  /// Yanlış deneme sayısı ve varsa beklemenin bitişi. Şifreli bölmede durur;
  /// uygulamayı kapatıp açmak beklemeyi sıfırlamaz.
  Future<(int, DateTime?)> _failures() async {
    final parts = (await _secrets.read(_failuresKey))?.split('|');
    if (parts == null || parts.length != 2) return (0, null);
    final until = int.tryParse(parts[1]);
    return (
      int.tryParse(parts[0]) ?? 0,
      until == null ? null : DateTime.fromMillisecondsSinceEpoch(until),
    );
  }

  /// Eski sürüm PIN'i herkes için ortak ve düz metin saklıyordu. Ebeveyn onu
  /// değiştirmişse hesabına taşınır; hazır 1234 taşınmaz, yenisi istenir.
  Future<String?> _read() async {
    final storage = _ref.read(localStorageProvider);
    final old = storage.oldParentPin;
    if (old != null) {
      if (PinRules.problem(old) == null &&
          await _secrets.read(_pinKey) == null) {
        await _secrets.write(_pinKey, old);
      }
      await storage.removeOldParentPin();
    }
    return _secrets.read(_pinKey);
  }
}

final parentPinProvider = Provider<ParentPin>(ParentPin.new);

/// Bekleme süresinin saati; testlerde ileri alınır.
final pinClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
