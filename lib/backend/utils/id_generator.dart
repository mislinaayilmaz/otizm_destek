import 'dart:math';

import 'package:otizm_destek/backend/config/app_config.dart';

/// Sahte (mock) veri katmanı için kimlik ve kod üretici.
/// Firestore'a geçildiğinde belge kimliklerini Firestore üretecek.
abstract final class IdGenerator {
  static final _random = Random.secure();

  static String id(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(1000)}';

  static String pairingCode() => List.generate(
    AppConfig.pairingCodeLength,
    (_) => _random.nextInt(10),
  ).join();

  /// Eşleşirken iki telefonda karşılaştırılan sayı (10–99).
  static String checkNumber() => '${10 + _random.nextInt(90)}';
}
