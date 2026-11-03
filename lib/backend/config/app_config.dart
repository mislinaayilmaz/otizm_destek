/// Uygulamanın hangi veri katmanıyla çalışacağı.
enum Backend {
  /// Bellek içi demo verisi; Firebase kurulumu gerektirmez.
  mock,

  /// Firebase Authentication + Cloud Firestore.
  firebase,
}

/// Uygulama genelindeki ayarlar ve kurallar.
abstract final class AppConfig {
  /// Derleme anında seçilir. Firebase ile çalıştırmak için:
  ///   flutter run --dart-define=BACKEND=firebase
  static const Backend backend = String.fromEnvironment('BACKEND') == 'firebase'
      ? Backend.firebase
      : Backend.mock;

  static bool get usesFirebase => backend == Backend.firebase;

  /// Çocuk cihazını profile bağlayan kodun hane sayısı.
  static const int pairingCodeLength = 6;

  /// Ebeveyn PIN'inin hane sayısı.
  static const int pinLength = 4;

  /// İlk kurulumda kullanılan ebeveyn PIN'i; ebeveyn ayarlardan değiştirir.
  static const String defaultParentPin = '1234';
}
