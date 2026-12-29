import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/services/notification_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/routes.dart';

import 'emergency.dart';

/// Ebeveyn alanı açıkken her çocuğun yardım çağrılarını ve telsize gelişini
/// dinler; yeni bir şey gelince bildirim ve ekranda uyarı gösterir.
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
  final _shownAlerts = <String>{};

  /// Son görüşte cevap bekleyen çağrılar.
  var _waiting = <String>{};

  AlertNotifier get _notifier => ref.read(alertNotifierProvider);

  void _onAlerts(List<EmergencyAlert> alerts) {
    // Ebeveyn bir çağrıyı ancak "geliyorum" dedikten sonra kapatabilir. Cevap
    // beklerken kaybolan çağrıyı çocuk "Yanlışlıkla bastım" ile iptal etmiştir.
    final open = {for (final alert in alerts) alert.id};
    _waiting.difference(open).forEach(_onMistake);
    _waiting = {
      for (final alert in alerts)
        if (alert.isActive) alert.id,
    };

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
        // Çocuk bu arada iptal ettiyse uyarı hiç açılmaz.
        if (mounted && _waiting.contains(alert.id)) {
          showEmergencyDialog(context, child: widget.child, alert: alert);
        }
      });
    }
  }

  /// Aynı kimlikli bildirim "yardım istiyor" bildiriminin yerine geçer.
  void _onMistake(String alertId) {
    final title = '${widget.child.name} yanlışlıkla bastı';
    _notifier.notify(
      id: alertId.hashCode,
      title: title,
      body: 'Yardım çağrısını kendisi iptal etti.',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 10),
        content: Text('$title. Yardım çağrısını kendisi iptal etti.'),
      ),
    );
  }

  bool _childOnWalkie = false;

  void _onPresence(WalkiePresence presence) {
    final here = presence.isHere(WalkieRole.child);
    final arrived = here && !_childOnWalkie;
    _childOnWalkie = here;
    if (!arrived || widget.onWalkieTab) return;
    _notifier.notify(
      id: '${widget.child.id}_telsiz'.hashCode,
      title: '📻 ${widget.child.name} telsizde',
      body: 'Konuşmak için telsizi açın.',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('📻 ${widget.child.name} telsizde, sizi bekliyor'),
        action: SnackBarAction(
          label: 'Konuş',
          onPressed: () {
            ref.read(selectedChildIdProvider.notifier).select(widget.child.id);
            context.go(Routes.parentWalkie);
          },
        ),
      ),
    );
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
      walkiePresenceProvider(widget.child.id),
      (_, next) => next.whenData(_onPresence),
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
