import 'package:otizm_destek/backend/utils/read_map.dart';

import 'child_settings.dart';
import 'saved_place.dart';

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.parentIds,
    required this.name,
    required this.age,
    required this.avatar,
    this.interests = const [],
    this.helpPhone,
    this.settings = const ChildSettings(),
    this.places = const [],
  });

  final String id;

  /// Bu çocuğu yönetebilen ebeveynler (ileride ikinci ebeveyn/bakıcı).
  final List<String> parentIds;

  final String name;
  final int age;

  /// Profil görseli; şimdilik emoji, ileride fotoğraf URL'si.
  final String avatar;

  /// İlgi alanları (ör. trenler, hayvanlar); içerik kişiselleştirmede kullanılır.
  final List<String> interests;

  /// Çocuk Yardım'a basıp ebeveyne internetten ulaşamazsa aranacak numara
  /// (E.164). Ebeveyn girer; çocuğun cihazı da okuyabilsin diye burada durur.
  final String? helpPhone;

  final ChildSettings settings;

  /// Ebeveynin haritada kaydettiği yerler (ev, okul…).
  final List<SavedPlace> places;

  ChildProfile copyWith({
    String? name,
    int? age,
    String? avatar,
    List<String>? interests,
    String? helpPhone,
    ChildSettings? settings,
    List<SavedPlace>? places,
  }) {
    return ChildProfile(
      id: id,
      parentIds: parentIds,
      name: name ?? this.name,
      age: age ?? this.age,
      avatar: avatar ?? this.avatar,
      interests: interests ?? this.interests,
      helpPhone: helpPhone ?? this.helpPhone,
      settings: settings ?? this.settings,
      places: places ?? this.places,
    );
  }

  Map<String, dynamic> toMap() => {
    'parentIds': parentIds,
    'name': name,
    'age': age,
    'avatar': avatar,
    'interests': interests,
    'helpPhone': helpPhone,
    'settings': settings.toMap(),
    'places': [for (final place in places) place.toMap()],
  };

  /// Adı veya ebeveyni okunamayan belge için `null`.
  static ChildProfile? tryFromMap(String id, Map<String, dynamic> map) {
    final name = map.read<String>('name');
    final parentIds = map.readStrings('parentIds');
    if (name == null || parentIds.isEmpty) return null;
    return ChildProfile(
      id: id,
      parentIds: parentIds,
      name: name,
      age: map.readInt('age', min: 0, max: 120) ?? 0,
      avatar: map.read<String>('avatar') ?? '🙂',
      interests: map.readStrings('interests'),
      helpPhone: map.read<String>('helpPhone'),
      settings: ChildSettings.fromMap(
        Map<String, dynamic>.from(map.read<Map>('settings') ?? const {}),
      ),
      places: [
        for (final place in map.readMaps('places'))
          ?SavedPlace.tryFromMap(place),
      ],
    );
  }
}
