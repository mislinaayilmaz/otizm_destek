import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/local/local_storage.dart';
import 'package:otizm_destek/backend/services/notification_service.dart';
import 'package:otizm_destek/backend/state/notification_access_controller.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Yardım çağrısı bildirimlerinin izni.
///
/// Ebeveyn alanına ilk girişte nedeni bir kez anlatılıp izin istenir; izin
/// kapalı kaldığı sürece ana sayfada uyarı kartı durur.
class NotificationReminder extends ConsumerStatefulWidget {
  const NotificationReminder({super.key});

  @override
  ConsumerState<NotificationReminder> createState() =>
      _NotificationReminderState();
}

class _NotificationReminderState extends ConsumerState<NotificationReminder>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _explainOnce());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(notificationAccessProvider.notifier).refresh();
    }
  }

  Future<void> _explainOnce() async {
    final storage = ref.read(localStorageProvider);
    if (storage.notificationsExplained) return;
    if (await ref.read(notificationAccessProvider.future) || !mounted) return;
    await storage.setNotificationsExplained();
    if (!mounted) return;
    final ok = await showConfirmDialog(
      context,
      title: 'Yardım çağrısını kaçırmayın',
      message:
          'Çocuğunuz Yardım\'a basınca telefonunuza bildirim gelsin. Bunun '
          'için bildirim izni gerekiyor.',
      confirmLabel: 'İzin ver',
      cancelLabel: 'Şimdi değil',
    );
    if (ok && mounted) {
      await ref.read(notificationAccessProvider.notifier).request();
    }
  }

  Future<void> _turnOn() async {
    final notifier = ref.read(alertNotifierProvider);
    final allowed = await ref
        .read(notificationAccessProvider.notifier)
        .request();
    if (!allowed) await notifier.openSettings();
  }

  @override
  Widget build(BuildContext context) {
    // Bilinmiyorken uyarı gösterme; yanlış alarm olmasın.
    final allowed = ref.watch(notificationAccessProvider).value ?? true;
    if (allowed) return const SizedBox.shrink();
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        color: AppColors.warningSoft,
        borderColor: AppColors.warning,
        onTap: _turnOn,
        child: Row(
          children: [
            const Icon(
              Icons.notifications_off_rounded,
              color: AppColors.warning,
              size: 28,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bildirimler kapalı', style: text.titleMedium),
                  Text(
                    'Yardım çağrısını ancak uygulama açıkken görürsünüz. '
                    'Açmak için dokunun.',
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
