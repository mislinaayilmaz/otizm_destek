/// Uygulamanın hangi veri katmanıyla çalışacağı.
enum Backend {
  /// Bellek içi demo verisi; Firebase kurulumu gerektirmez.
  mock,

  /// Firebase Authentication + Cloud Firestore.
  firebase,
}

/// Derleme anında verilen ayarlar.
///
/// Firebase ile çalıştırmak için:
///   flutter run --dart-define=BACKEND=firebase
abstract final class AppConfig {
  static const Backend backend = String.fromEnvironment('BACKEND') == 'firebase'
      ? Backend.firebase
      : Backend.mock;

  static bool get usesFirebase => backend == Backend.firebase;
}
