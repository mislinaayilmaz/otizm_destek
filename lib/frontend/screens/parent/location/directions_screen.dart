import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/logic/alert_location.dart';
import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/services/location_service.dart';
import 'package:otizm_destek/backend/services/map_service.dart';
import 'package:otizm_destek/backend/state/data_providers.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/distance_text.dart';
import 'package:otizm_destek/frontend/utils/maps.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/utils/time_format.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

enum _Problem { noAccess, noRoute }

/// Ebeveynin bulunduğu yerden çocuğa, uygulamanın içinde yol tarifi.
///
/// Çocuk veya ebeveyn belirgin biçimde yer değiştirince yol yenilenir.
class DirectionsScreen extends ConsumerStatefulWidget {
  const DirectionsScreen({super.key, required this.childId});

  final String childId;

  @override
  ConsumerState<DirectionsScreen> createState() => _DirectionsScreenState();
}

class _DirectionsScreenState extends ConsumerState<DirectionsScreen>
    with WidgetsBindingObserver {
  /// Bu kadar yakındaysa yol çizilmez.
  static const _nearM = 50.0;

  /// Yolun yenilenmesi için gereken yer değişikliği.
  static const _childMovedM = 50.0;
  static const _parentMovedM = 100.0;

  StreamSubscription<LocationFix>? _myMoves;
  GeoPoint? _me;
  GeoPoint? _child;

  TravelMode _mode = TravelMode.drive;
  MapRoute? _route;
  _Problem? _problem;
  bool _loading = true;

  /// Geç gelen eski cevap yenisinin yerine geçmesin.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _child = _childPlace();
    for (final source in [
      childStatusProvider(widget.childId),
      openAlertsProvider(widget.childId),
    ]) {
      ref.listenManual(source, (_, _) => _onChildMoved());
    }
    _findMe();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _myMoves?.cancel();
    super.dispose();
  }

  /// Ebeveyn iPhone Ayarları'ndan izin verip dönünce yeniden denenir.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _problem == _Problem.noAccess) {
      _findMe();
    }
  }

  /// Açık yardım çağrısı varsa onun konumuyla son konumdan yeni olanı.
  GeoPoint? _childPlace() {
    final status = ref.read(childStatusProvider(widget.childId)).value;
    final alert = ref
        .read(openAlertsProvider(widget.childId))
        .value
        ?.firstOrNull;
    final place = alert == null
        ? lastLocation(status)
        : alertLocation(alert, status);
    return place == null ? null : (lat: place.latitude, lng: place.longitude);
  }

  static double _between(GeoPoint a, GeoPoint b) =>
      Geo.distanceM(a.lat, a.lng, b.lat, b.lng);

  void _onChildMoved() {
    final now = _childPlace();
    if (now == null) return;
    final before = _child;
    if (before != null && _between(before, now) < _childMovedM) return;
    _child = now;
    _findRoute();
  }

  Future<void> _findMe() async {
    final location = ref.read(locationServiceProvider);
    var access = await location.access();
    if (access == LocationAccess.notAsked) {
      access = await location.requestWhenInUse();
    }
    final fix = access.granted
        ? await location.current() ?? await location.lastKnown()
        : null;
    if (!mounted) return;
    if (fix == null) {
      setState(() {
        _loading = false;
        _problem = access.granted ? _Problem.noRoute : _Problem.noAccess;
      });
      return;
    }
    _me = (lat: fix.latitude, lng: fix.longitude);
    _myMoves ??= location.watch(inBackground: false).listen((fix) {
      final now = (lat: fix.latitude, lng: fix.longitude);
      if (_between(_me!, now) < _parentMovedM) return;
      _me = now;
      _findRoute();
    }, onError: (Object e) => debugPrint('Konumunuz izlenemedi: $e'));
    await _findRoute();
  }

  bool get _isNear =>
      _me != null && _child != null && _between(_me!, _child!) < _nearM;

  Future<void> _findRoute() async {
    final from = _me, to = _child;
    if (!mounted) return;
    if (from == null || to == null || _isNear) {
      return setState(() {
        _loading = false;
        _route = null;
        if (from != null) _problem = null;
      });
    }
    final request = ++_request;
    setState(() => _loading = true);
    final route = await ref
        .read(mapServiceProvider)
        .route(from: from, to: to, mode: _mode);
    if (!mounted || request != _request) return;
    setState(() {
      _loading = false;
      _route = route;
      _problem = route == null ? _Problem.noRoute : null;
    });
  }

  void _setMode(TravelMode mode) {
    _mode = mode;
    _route = null;
    _me == null ? _findMe() : _findRoute();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final child = ref.watch(childProvider(widget.childId)).value;
    final status = ref.watch(childStatusProvider(widget.childId)).value;
    final at = _childPlace();

    return Scaffold(
      appBar: AppBar(title: Text(strings.routeTitle)),
      body: Column(
        children: [
          Expanded(
            flex: 6,
            child: AppMap(
              child: child == null || at == null
                  ? null
                  : MapChild(
                      at: at,
                      name: child.name,
                      emoji: child.avatar,
                      accuracyM: status?.locationAccuracyM,
                    ),
              places: child?.places ?? const [],
              route: _route?.points ?? const [],
              showsUser: true,
              fit: _route?.points ?? [?at, ?_me],
              fitKey: '${at != null}/${_me != null}/$_mode/${_route != null}',
            ),
          ),
          Expanded(
            flex: 5,
            child: SafeArea(
              top: false,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  if (child != null && status?.locationUpdatedAt != null) ...[
                    Text(
                      strings.routeChildSeen(
                        child.name,
                        context.strings.ago(status!.locationUpdatedAt!),
                      ),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  SegmentedButton<TravelMode>(
                    segments: [
                      ButtonSegment(
                        value: TravelMode.drive,
                        icon: const Icon(Icons.directions_car_rounded),
                        label: Text(strings.routeDrive),
                      ),
                      ButtonSegment(
                        value: TravelMode.walk,
                        icon: const Icon(Icons.directions_walk_rounded),
                        label: Text(strings.routeWalk),
                      ),
                    ],
                    selected: {_mode},
                    showSelectedIcon: false,
                    onSelectionChanged: (modes) => _setMode(modes.single),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ..._details(child?.name ?? '', hasPlace: at != null),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _details(String name, {required bool hasPlace}) {
    final strings = context.strings;
    final text = Theme.of(context).textTheme;
    if (!hasPlace) return [Text(strings.routeNoChild(name))];
    if (_isNear) {
      return [Text(strings.routeNear(name), style: text.titleMedium)];
    }
    final route = _route;
    if (route == null) {
      return switch (_problem) {
        _ when _loading => const [Center(child: CircularProgressIndicator())],
        _Problem.noAccess => [
          Text(strings.routeNoAccess, style: text.bodyLarge),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: strings.openSettings,
            onPressed: ref.read(locationServiceProvider).openSettings,
          ),
        ],
        _ => [
          Text(strings.routeFailed, style: text.bodyLarge),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: strings.tryAgain,
            onPressed: () {
              setState(() => _loading = true);
              _me == null ? _findMe() : _findRoute();
            },
          ),
        ],
      };
    }
    return [
      Text(context.strings.duration(route.duration), style: text.headlineSmall),
      Text(
        strings.routeSummary(
          distanceText(context.strings, route.distanceM),
          TimeFormat.hourMinute(DateTime.now().add(route.duration)),
        ),
        style: text.bodyMedium,
      ),
      const SizedBox(height: AppSpacing.sm),
      for (final step in route.steps)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(step.text),
          trailing: step.distanceM < 1
              ? null
              : Text(
                  distanceText(context.strings, step.distanceM),
                  style: text.bodyMedium,
                ),
        ),
      const SizedBox(height: AppSpacing.sm),
      OutlinedButton.icon(
        onPressed: () => openVoiceDirections(_child!, _mode),
        icon: const Icon(Icons.volume_up_rounded),
        label: Text(strings.routeVoice),
      ),
    ];
  }
}
