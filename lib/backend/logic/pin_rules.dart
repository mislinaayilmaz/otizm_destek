/// Ebeveyn PIN'inin kuralları.
abstract final class PinRules {
  /// Bu kadar yanlıştan sonra beklemek gerekir.
  static const freeAttempts = 5;

  static const _waits = [
    Duration(minutes: 1),
    Duration(minutes: 5),
    Duration(minutes: 15),
    Duration(hours: 1),
  ];

  /// Çocuğun ilk deneyeceği PIN'ler: aynı rakam ve sıralı rakamlar.
  static bool isEasy(String pin) {
    final digits = [for (final c in pin.codeUnits) c - 0x30];
    final steps = {
      for (var i = 1; i < digits.length; i++) digits[i] - digits[i - 1],
    };
    return steps.length == 1 && const {0, 1, -1}.contains(steps.single);
  }

  /// Üst üste [failures] yanlıştan sonra ne kadar beklenecek?
  static Duration waitAfter(int failures) {
    if (failures < freeAttempts) return Duration.zero;
    final index = failures - freeAttempts;
    return _waits[index < _waits.length ? index : _waits.length - 1];
  }
}
