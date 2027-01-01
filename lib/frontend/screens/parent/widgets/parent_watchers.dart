import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:otizm_destek/backend/local/language.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/services/notification_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';
import 'package:otizm_destek/backend/state/place_news.dart';

import 'package:otizm_destek/frontend/routes.dart';
import 'package:otizm_destek/frontend/screens/parent/location/place_event_text.dart';

import 'package:otizm_destek/l10n/app_strings.dart';

import 'device_approval.dart';
import 'emergency.dart';

/// Ebeveyn alanı açıkken her çocuğun yardım çağrılarını, telsize gelişini,
/// kayıtlı yerlerden çıkışını ve bağlanmak isteyen telefonları dinler; yeni bir şey gelince bildirim ve ekranda uyarı gösterir.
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

  /// Dinleyiciler ekran kurulurken de çalışır; orada `context.strings` okunamaz.
  AppStrings get _strings => ref.read(stringsProvider);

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
        title: _strings.helpNoticeTitle(widget.child.name),
        body: _strings.helpNoticeBody,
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
    final title = _strings.helpMistakeTitle(widget.child.name);
    _notifier.notify(
      id: alertId.hashCode,
      title: title,
      body: _strings.helpMistakeBody,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 10),
        content: Text(_strings.helpMistakeToast(title)),
      ),
    );
  }

  final _shownRequests = <String>{};

  void _onDevices(List<ChildDevice> devices) {
    for (final device in devices.where((device) => !device.approved)) {
      if (!_shownRequests.add('${device.id}/${device.checkNumber}')) continue;
      _notifier.notify(
        id: device.id.hashCode,
        title: _strings.newPhoneNotice(widget.child.name),
        body: _strings.newPhoneNoticeBody,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showDeviceApproval(context, child: widget.child, device: device);
        }
      });
    }
  }

  /// Bundan eski olay bildirim olmaz; ana sayfadaki "Siz yokken" kartında durur.
  static const _freshNews = Duration(minutes: 2);

  final _shownNews = <DateTime>{};

  /// Çocuk kayıtlı bir yerden çıktı, girdi veya yer değiştirdi.
  void _onStatus(ChildStatus status) {
    final strings = _strings;
    final child = widget.child;
    final seenAt = ref.read(placeNewsSeenProvider(child.id));
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final onScreen =
        lifecycle == null || lifecycle == AppLifecycleState.resumed;

    for (final event in status.placeEvents) {
      final isMove = event.kind == PlaceEventKind.moved;
      if (!event.at.isAfter(seenAt) ||
          DateTime.now().difference(event.at) > _freshNews ||
          !_shownNews.add(event.at)) {
        continue;
      }
      final wanted = isWantedNews(
        event,
        child.places,
        movementNotice: ref.read(movementNoticeProvider),
      );
      // Ebeveyn haritaya bakıyorken her adım için ayrıca haber verilmez.
      if (!wanted || (isMove && onScreen)) continue;

      final what = placeEventText(strings, event);
      final locked =
          event.kind == PlaceEventKind.left &&
          child.places.any((p) => p.id == event.placeId && p.lockOutside);
      final title = isMove
          ? strings.eventMovedTitle(child.name)
          : strings.eventTitle(child.name, what);
      _notifier.notify(
        id: '${child.id}_yer_${event.at.millisecondsSinceEpoch}'.hashCode,
        title: title,
        body: [
          if (isMove) what,
          if (locked) strings.eventBodyLocked,
          strings.eventBody,
        ].join(' · '),
        urgent: event.kind == PlaceEventKind.left,
      );
      if (!onScreen) continue;
      _showOnScreen(title, event.at);
    }
  }

  void _showOnScreen(String title, DateTime at) {
    final child = widget.child;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Ebeveynin henüz görmediği daha eski bir olay varsa kart kalır.
      if (ref.read(awayNewsProvider(child.id)).length <= 1) {
        ref.read(placeNewsSeenProvider(child.id).notifier).markSeen(at);
      }
      _showNotice(title, _strings.seeLocation, Routes.parentLocation);
    });
  }

  /// Ekranın altında haber ve onu açan düğme; 10 saniye sonra kapanır.
  void _showNotice(String text, String button, String route) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 10),
        // Flutter düğmeli haberi yoksa kapatmaz; alttaki ekranı örter.
        persist: false,
        content: Text(text),
        action: SnackBarAction(
          label: button,
          onPressed: () {
            ref.read(selectedChildIdProvider.notifier).select(widget.child.id);
            context.go(route);
          },
        ),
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
      title: _strings.walkieNotice(widget.child.name),
      body: _strings.walkieNoticeBody,
    );
    _showNotice(
      _strings.walkieNoticeToast(widget.child.name),
      _strings.talk,
      Routes.parentWalkie,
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
      childStatusProvider(widget.child.id),
      (_, next) => next.whenData(_onStatus),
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
