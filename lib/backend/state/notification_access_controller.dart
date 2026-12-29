import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/services/notification_service.dart';

/// Ebeveynin telefonu bildirim gösterebiliyor mu?
///
/// İzin iPhone Ayarlar'dan da değişebildiği için uygulamaya her dönüşte
/// [refresh] çağrılır.
class NotificationAccessController extends AsyncNotifier<bool> {
  AlertNotifier get _notifier => ref.read(alertNotifierProvider);

  @override
  Future<bool> build() => _notifier.isAllowed();

  Future<void> refresh() async {
    state = AsyncData(await _notifier.isAllowed());
  }

  /// İzni sorar; verildiyse `true` döner.
  Future<bool> request() async {
    final allowed = await _notifier.requestPermission();
    state = AsyncData(allowed);
    return allowed;
  }
}

final notificationAccessProvider =
    AsyncNotifierProvider<NotificationAccessController, bool>(
      NotificationAccessController.new,
    );
