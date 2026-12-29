import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/services/notification_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/routes.dart';

import 'device_approval.dart';
import 'emergency.dart';

/// Ebeveyn alanı açıkken her çocuğun yardım çağrılarını, telsize gelişini ve
/// bağlanmak isteyen telefonları dinler; yeni bir şey gelince bildirim ve ekranda uyarı gösterir.
class ParentWatchers extends ConsumerStatefulWidget {
  const ParentWatchers({super.key, required this.location});

  /// Kullanıcı zaten telsiz sekmesindeyse telsiz bildirimi gösterilmez.
  final String location;

  @override
  ConsumerState<ParentWatchers> createState() => _ParentWatchersState();
}

class _ParentWatchersState extends ConsumerState<ParentWatchers> {
  List<ChildProfile> _children = const [];

  @override
  void initState() {
    super.initState();
    // `ref.watch` değil: ana ekranın üstünde başka sayfa açıkken Riverpod onu
    // duraklatır ve o sırada eklenen çocuk hiç dinlenmezdi.
    ref.listenManual(
      myChildrenProvider,
      (_, next) =>
          next.whenData((children) => setState(() => _children = children)),
      fireImmediately: true,
    );
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      for (final child in _children)
        _ChildWatcher(
          key: ValueKey(child.id),
          child: child,
          onWalkieTab: widget.location == Routes.parentWalkie,
        ),
    ],
  );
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

  final _shownRequests = <String>{};

  void _onDevices(List<ChildDevice> devices) {
    for (final device in devices.where((device) => !device.approved)) {
      if (!_shownRequests.add('${device.id}/${device.checkNumber}')) continue;
      _notifier.notify(
        id: device.id.hashCode,
        title: '${widget.child.name} için yeni telefon',
        body: 'Bağlanmak istiyor. Onaylamak için uygulamayı açın.',
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showDeviceApproval(context, child: widget.child, device: device);
        }
      });
    }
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
    ref.listenManual(
      childDevicesProvider(widget.child.id),
      (_, next) => next.whenData(_onDevices),
      fireImmediately: true,
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
