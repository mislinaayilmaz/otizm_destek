import 'package:otizm_destek/backend/utils/read_map.dart';

import 'activity_type.dart';
import 'location_access.dart';
import 'place_event.dart';

/// Çocuk cihazının ebeveyne gönderdiği anlık durum.
class ChildStatus {
  const ChildStatus({
    required this.childId,
    this.currentActivity,
    this.lastSeenAt,
    this.latitude,
    this.longitude,
    this.locationAccuracyM,
    this.locationUpdatedAt,
    this.locationAccess,
    this.locationPrecise,
    this.sharedPhone = false,
    this.stars = 0,
    this.placeEvents = const [],
  });

  final String childId;

  /// Çocuğun şu an açık olan etkinliği; `null` ise ana ekranda veya uygulama kapalı.
  final ActivityType? currentActivity;

  /// Çocuk cihazından gelen son sinyal.
  final DateTime? lastSeenAt;

  final double? latitude;
  final double? longitude;

  /// Konum ölçümünün kesinliği (metre); eski kayıtlarda yok.
  final double? locationAccuracyM;
  final DateTime? locationUpdatedAt;

  /// Çocuk cihazının konum izni; eski uygulama sürümünden gelen kayıtta yok.
  final LocationAccess? locationAccess;

  /// iPhone'da "Kesin Konum" açık mı? Kapalıysa konum kilometreler düzeyinde yaklaşıktır.
  final bool? locationPrecise;

  /// Çocuk, ebeveynin telefonunu kullanıyor (aynı telefon modu): konum o telefonundur.
  final bool sharedPhone;

  /// Ödül sisteminde biriken yıldızlar.
  final int stars;

  /// Kayıtlı yerlere giriş-çıkış ve hareket, eskiden yeniye (son 20).
  final List<PlaceEvent> placeEvents;

  bool get hasLocation => latitude != null && longitude != null;

  /// Konum izni bilgisini değiştirir; diğer alanlar aynı kalır.
  ChildStatus withLocationState({
    required LocationAccess access,
    required bool? precise,
    required bool sharedPhone,
  }) => ChildStatus(
    childId: childId,
    currentActivity: currentActivity,
    lastSeenAt: lastSeenAt,
    latitude: latitude,
    longitude: longitude,
    locationAccuracyM: locationAccuracyM,
    locationUpdatedAt: locationUpdatedAt,
    locationAccess: access,
    locationPrecise: precise,
    sharedPhone: sharedPhone,
    stars: stars,
    placeEvents: placeEvents,
  );

  ChildStatus copyWith({
    ActivityType? currentActivity,
    bool clearActivity = false,
    DateTime? lastSeenAt,
    double? latitude,
    double? longitude,
    double? locationAccuracyM,
    DateTime? locationUpdatedAt,
    int? stars,
    List<PlaceEvent>? placeEvents,
  }) {
    return ChildStatus(
      childId: childId,
      currentActivity: clearActivity
          ? null
          : currentActivity ?? this.currentActivity,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationAccuracyM: locationAccuracyM ?? this.locationAccuracyM,
      locationUpdatedAt: locationUpdatedAt ?? this.locationUpdatedAt,
      locationAccess: locationAccess,
      locationPrecise: locationPrecise,
      sharedPhone: sharedPhone,
      stars: stars ?? this.stars,
      placeEvents: placeEvents ?? this.placeEvents,
    );
  }

  Map<String, dynamic> toMap() => {
    'currentActivity': currentActivity?.name,
    'lastSeenAt': lastSeenAt?.millisecondsSinceEpoch,
    'latitude': latitude,
    'longitude': longitude,
    'locationAccuracyM': locationAccuracyM,
    'locationUpdatedAt': locationUpdatedAt?.millisecondsSinceEpoch,
    'locationPermission': locationAccess?.name,
    'locationPrecise': locationPrecise,
    'sharedPhone': sharedPhone,
    'stars': stars,
    'placeEvents': [for (final event in placeEvents) event.toMap()],
  };

  factory ChildStatus.fromMap(String childId, Map<String, dynamic> map) {
    return ChildStatus(
      childId: childId,
      currentActivity: ActivityType.tryParse(
        map.read<String>('currentActivity'),
      ),
      lastSeenAt: map.readTime('lastSeenAt'),
      latitude: map.readDouble('latitude'),
      longitude: map.readDouble('longitude'),
      locationAccuracyM: map.readDouble('locationAccuracyM'),
      locationUpdatedAt: map.readTime('locationUpdatedAt'),
      locationAccess: LocationAccess.tryParse(
        map.read<String>('locationPermission'),
      ),
      locationPrecise: map.read<bool>('locationPrecise'),
      sharedPhone: map.read<bool>('sharedPhone') ?? false,
      stars: map.read<int>('stars') ?? 0,
      placeEvents: [
        for (final event in map.readMaps('placeEvents'))
          ?PlaceEvent.tryFromMap(event),
      ],
    );
  }
}
