import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Ebeveyn telefonuna düşen bildirimler (acil yardım, telsiz mesajı).
///
/// Şu an uygulama açıkken veya arka plandayken Firestore'u dinleyerek yerel
/// bildirim gösterir. Uygulama tamamen kapalıyken de bildirim gelmesi için
/// FCM + Cloud Functions gerekir (Firebase Blaze planı ve Apple Developer hesabı).
abstract class AlertNotifier {
  Future<void> initialize();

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

  @override
  Future<void> initialize() => _ready ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          iOS: DarwinInitializationSettings(),
        ),
      )
      .then((_) {});

  @override
  Future<void> notify({
    required int id,
    required String title,
    required String body,
    bool urgent = false,
  }) async {
    await initialize();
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

  @override
  Future<void> initialize() async {}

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
