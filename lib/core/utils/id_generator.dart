import 'dart:math';

import '../constants/app_constants.dart';

/// Sahte (mock) veri katmanı için kimlik ve kod üretici.
/// Firestore'a geçildiğinde belge kimliklerini Firestore üretecek.
abstract final class IdGenerator {
  static final _random = Random();

  static String id(String prefix) =>
      '${prefix}_${DateTime.now().microsecondsSinceEpoch}_${_random.nextInt(1000)}';

  static String pairingCode() => List.generate(
    AppConstants.pairingCodeLength,
    (_) => _random.nextInt(10),
  ).join();
}
