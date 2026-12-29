import 'package:otizm_destek/backend/logic/geo.dart';
import 'package:otizm_destek/backend/utils/read_map.dart';

/// Ebeveynin haritada kaydettiği yer (ev, okul…): çocuk çıkınca veya girince
/// haber verir, istenirse çocuk dışarıdayken uygulamayı kilitler.
class SavedPlace {
  const SavedPlace({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.radiusM = defaultRadiusM,
    this.notifyExit = true,
    this.notifyEnter = false,
    this.lockOutside = false,
  });

  /// Telefonun ölçümü şehirde 30–50 metre şaşabilir; daha küçük alan yanlış
  /// haber üretir.
  static const minRadiusM = 100;
  static const maxRadiusM = 1000;
  static const defaultRadiusM = 150;

  /// Bir çocuk için kaydedilebilecek en çok yer.
  static const maxCount = 10;
  static const maxNameLength = 30;

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final int radiusM;
  final bool notifyExit;
  final bool notifyEnter;

  /// Çocuk bu yerin dışındayken oyun, video ve sohbet kapansın mı?
  final bool lockOutside;

  /// Yer taşınınca veya büyüyüp küçülünce değişir: çocuğun içeride mi dışarıda
  /// mı olduğu baştan belirlenir, eski bilgiyle yanlış haber verilmez.
  String get areaKey => '$id|$latitude|$longitude|$radiusM';

  GeoPoint get center => (lat: latitude, lng: longitude);

  double distanceTo(double lat, double lng) =>
      Geo.distanceM(latitude, longitude, lat, lng);

  bool contains(double lat, double lng) => distanceTo(lat, lng) <= radiusM;

  SavedPlace copyWith({
    String? id,
    String? name,
    double? latitude,
    double? longitude,
    int? radiusM,
    bool? notifyExit,
    bool? notifyEnter,
    bool? lockOutside,
  }) => SavedPlace(
    id: id ?? this.id,
    name: name ?? this.name,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    radiusM: radiusM ?? this.radiusM,
    notifyExit: notifyExit ?? this.notifyExit,
    notifyEnter: notifyEnter ?? this.notifyEnter,
    lockOutside: lockOutside ?? this.lockOutside,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'radiusM': radiusM,
    'notifyExit': notifyExit,
    'notifyEnter': notifyEnter,
    'lockOutside': lockOutside,
  };

  /// Kimliği, adı veya konumu okunamayan yer için `null`.
  static SavedPlace? tryFromMap(Map<String, dynamic> map) {
    final id = map.read<String>('id');
    final name = map.read<String>('name');
    final lat = map.readDouble('latitude');
    final lng = map.readDouble('longitude');
    if (id == null || name == null || lat == null || lng == null) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return SavedPlace(
      id: id,
      name: name,
      latitude: lat,
      longitude: lng,
      radiusM:
          map.readInt('radiusM', min: minRadiusM, max: maxRadiusM) ??
          defaultRadiusM,
      notifyExit: map.read<bool>('notifyExit') ?? true,
      notifyEnter: map.read<bool>('notifyEnter') ?? false,
      lockOutside: map.read<bool>('lockOutside') ?? false,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SavedPlace &&
      other.areaKey == areaKey &&
      other.name == name &&
      other.notifyExit == notifyExit &&
      other.notifyEnter == notifyEnter &&
      other.lockOutside == lockOutside;

  @override
  int get hashCode =>
      Object.hash(areaKey, name, notifyExit, notifyEnter, lockOutside);
}
