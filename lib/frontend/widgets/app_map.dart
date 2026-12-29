import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/models/saved_place.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';

/// Haritada avatarıyla gösterilen çocuk.
class MapChild {
  const MapChild({
    required this.at,
    required this.name,
    required this.emoji,
    this.accuracyM,
  });

  final GeoPoint at;
  final String name;
  final String emoji;
  final double? accuracyM;
}

/// Uygulamanın içindeki Apple haritası.
///
/// Yerel tarafı `ios/Runner/NativeMap.swift`; iPhone dışında (testler) düz bir
/// zemin çizilir.
class AppMap extends StatefulWidget {
  const AppMap({
    super.key,
    this.child,
    this.places = const [],
    this.route = const [],
    this.showsUser = false,
    this.interactive = true,
    this.fit = const [],
    this.fitKey = '',
    this.onTap,
  });

  final MapChild? child;
  final List<SavedPlace> places;

  /// Çizilecek yol.
  final List<GeoPoint> route;

  /// Bu telefonun kendi yeri mavi noktayla görünsün mü?
  final bool showsUser;

  /// Kaydırılıp yakınlaştırılabilsin mi?
  final bool interactive;

  /// Ekrana sığması gereken noktalar. Harita yalnızca [fitKey] değişince
  /// yeniden ortalanır; kullanıcının kaydırdığı harita geri atılmaz.
  final List<GeoPoint> fit;
  final String fitKey;

  final ValueChanged<GeoPoint>? onTap;

  @override
  State<AppMap> createState() => _AppMapState();
}

class _AppMapState extends State<AppMap> {
  MethodChannel? _channel;

  static List<double> _flat(List<GeoPoint> points) => [
    for (final point in points) ...[point.lat, point.lng],
  ];

  Map<String, Object?> get _args => {
    'child': switch (widget.child) {
      null => null,
      final child => {
        'lat': child.at.lat,
        'lng': child.at.lng,
        'name': child.name,
        'emoji': child.emoji,
        'accuracyM': child.accuracyM,
      },
    },
    'places': [
      for (final place in widget.places)
        {
          'lat': place.latitude,
          'lng': place.longitude,
          'name': place.name,
          'radiusM': place.radiusM,
        },
    ],
    'route': _flat(widget.route),
    'showsUser': widget.showsUser,
    'interactive': widget.interactive,
    'fit': _flat(widget.fit),
    'fitKey': widget.fitKey,
  };

  void _onCreated(int id) {
    _channel = MethodChannel('otizm/map_$id')
      ..setMethodCallHandler((call) async {
        final at = call.arguments as Map<dynamic, dynamic>;
        widget.onTap?.call((
          lat: at['lat'] as double,
          lng: at['lng'] as double,
        ));
      });
    _update();
  }

  void _update() => _channel
      ?.invokeMethod<void>('update', _args)
      .catchError((Object e) => debugPrint('Harita çizilemedi: $e'));

  @override
  void didUpdateWidget(AppMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      return const ColoredBox(
        color: AppColors.primarySoft,
        child: Center(child: Icon(Icons.map_outlined, size: 48)),
      );
    }
    return IgnorePointer(
      ignoring: !widget.interactive,
      child: UiKitView(
        viewType: 'otizm/map',
        creationParams: _args,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onCreated,
        // Harita bir listenin içindeyken de parmakla kaydırılabilsin.
        gestureRecognizers: {
          Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
        },
      ),
    );
  }
}
