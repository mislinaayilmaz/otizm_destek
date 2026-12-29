import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

/// Ebeveyn telefonuna düşen bildirimler (acil yardım, telsiz mesajı).
///
/// Şu an uygulama açıkken veya arka plandayken Firestore'u dinleyerek yerel
/// bildirim gösterir. Uygulama tamamen kapalıyken de bildirim gelmesi için
/// FCM + Cloud Functions gerekir (Firebase Blaze planı ve Apple Developer hesabı).
abstract class AlertNotifier {
  /// Telefon şu an bildirim gösterebiliyor mu?
  Future<bool> isAllowed();

  /// iPhone'un izin penceresini açar ve sonucu döner. Pencere yalnızca bir kez
  /// çıkar; daha önce reddedildiyse hemen `false` döner ([openSettings]).
  Future<bool> requestPermission();

  /// Uygulamanın iPhone Ayarlar sayfasını açar.
  Future<void> openSettings();

  Future<void> notify({
    required int id,
    required String title,
    required String body,
    bool urgent = false,
  });
}

class DeviceAlertNotifier implements AlertNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  /// İzin burada sorulmaz; ebeveyne önce açıklanır ([requestPermission]).
  Future<void> _initialize() => _ready ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
      )
      .then((_) {});

  Future<IOSFlutterLocalNotificationsPlugin?> _ios() async {
    await _initialize();
    return _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
  }

  @override
  Future<bool> isAllowed() async {
    final options = await (await _ios())?.checkPermissions();
    return options?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async =>
      await (await _ios())?.requestPermissions(
        alert: true,
        sound: true,
        badge: true,
      ) ??
      false;

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();

  @override
  Future<void> notify({
    required int id,
    required String title,
    required String body,
    bool urgent = false,
  }) async {
    await _initialize();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBanner: true,
          presentList: true,
          presentSound: true,
          // Acil çağrı "Odak" modunda bile görünsün.
          interruptionLevel: urgent
              ? InterruptionLevel.timeSensitive
              : InterruptionLevel.active,
        ),
      ),
    );
  }
}

/// Testler için: gösterilen bildirimleri biriktirir.
class FakeAlertNotifier implements AlertNotifier {
  final shown = <String>[];

  /// Bildirim izni şu an var mı; sorulursa ebeveyn kabul eder mi?
  bool allowed = true;
  bool willAllow = true;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> requestPermission() async {
    requests++;
    return allowed = allowed || willAllow;
  }

  @override
  Future<void> openSettings() async => settingsOpened++;

  @override
  Future<void> notify({
    required int id,
    required String title,
    required String body,
    bool urgent = false,
  }) async {
    shown.add(title);
    debugPrint('[Bildirim] $title — $body');
  }
}

final alertNotifierProvider = Provider<AlertNotifier>(
  (ref) => DeviceAlertNotifier(),
);
