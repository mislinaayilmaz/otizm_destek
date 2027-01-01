import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    followAppLanguage()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Apple Haritalar'ın yol tarifi ve sistem metinleri de uygulamada seçilen
  /// dilde gelsin. iOS bu ayarı uygulamanın bir sonraki açılışında okur.
  private func followAppLanguage() {
    let defaults = UserDefaults.standard
    let chosen = defaults.string(forKey: "flutter.language") ?? "en"
    defaults.set([chosen], forKey: "AppleLanguages")
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NativeMapPlugin") {
      NativeMapPlugin.register(with: registrar)
    }
  }
}
