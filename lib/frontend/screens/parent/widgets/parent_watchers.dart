import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/services/notification_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/routes.dart';

import 'emergency.dart';

/// Ebeveyn alanı açıkken her çocuğun yardım çağrılarını ve telsiz
/// mesajlarını dinler; yeni bir şey gelince bildirim ve ekranda uyarı gösterir.
class ParentWatchers extends ConsumerWidget {
  const ParentWatchers({super.key, required this.location});

  /// Kullanıcı zaten telsiz sekmesindeyse telsiz bildirimi gösterilmez.
  final String location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(myChildrenProvider).value ?? const [];
    return Stack(
      children: [
        for (final child in children)
          _ChildWatcher(
            key: ValueKey(child.id),
            child: child,
            onWalkieTab: location == Routes.parentWalkie,
          ),
      ],
    );
  }
}

class _ChildWatcher extends ConsumerStatefulWidget {
  const _ChildWatcher({
    super.key,
    required this.child,
    required this.onWalkieTab,
  });

  final ChildProfile child;
  final bool onWalkieTab;

  @override
  ConsumerState<_ChildWatcher> createState() => _ChildWatcherState();
}

class _ChildWatcherState extends ConsumerState<_ChildWatcher> {
  final _startedAt = DateTime.now();
  final _shownAlerts = <String>{};
  final _seenMessages = <String>{};

  AlertNotifier get _notifier => ref.read(alertNotifierProvider);

  void _onAlerts(List<EmergencyAlert> alerts) {
    for (final alert in alerts.where((a) => a.isActive)) {
      if (!_shownAlerts.add(alert.id)) continue;
      _notifier.notify(
        id: alert.id.hashCode,
        title: '🆘 ${widget.child.name} yardım istiyor',
        body: 'Uygulamayı açıp çocuğunuza gördüğünüzü bildirin.',
        urgent: true,
      );
      // Dinleyici çizim sırasında tetiklenebilir; pencere bir sonraki karede açılır.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showEmergencyDialog(context, ref, child: widget.child, alert: alert);
        }
      });
    }
  }

  void _onMessages(List<VoiceMessage> messages) {
    for (final m in messages) {
      // Açılıştan önceki mesajlar ve kendi mesajlarımız bildirim olmaz.
      if (m.from != MessageSender.child ||
          m.heard ||
          m.createdAt.isBefore(_startedAt) ||
          !_seenMessages.add(m.id)) {
        continue;
      }
      if (widget.onWalkieTab) continue;
      _notifier.notify(
        id: m.id.hashCode,
        title: '📻 ${widget.child.name}',
        body: 'Yeni telsiz mesajı',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('📻 ${widget.child.name} telsizden mesaj gönderdi'),
          action: SnackBarAction(
            label: 'Dinle',
            onPressed: () {
              ref
                  .read(selectedChildIdProvider.notifier)
                  .select(widget.child.id);
              context.go(Routes.parentWalkie);
            },
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    // Uygulama açılmadan önce gelmiş, hâlâ açık bir çağrı da kaçırılmasın.
    ref.listenManual(
      openAlertsProvider(widget.child.id),
      (_, next) => next.whenData(_onAlerts),
      fireImmediately: true,
    );
    ref.listenManual(
      voiceMessagesProvider(widget.child.id),
      (_, next) => next.whenData(_onMessages),
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
