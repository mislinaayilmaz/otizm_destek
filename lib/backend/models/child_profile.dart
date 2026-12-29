import 'child_settings.dart';

class ChildProfile {
  const ChildProfile({
    required this.id,
    required this.parentIds,
    required this.name,
    required this.age,
    required this.avatar,
    required this.pairingCode,
    this.interests = const [],
    this.helpPhone,
    this.settings = const ChildSettings(),
  });

  final String id;

  /// Bu çocuğu yönetebilen ebeveynler (ileride ikinci ebeveyn/bakıcı).
  final List<String> parentIds;

  final String name;
  final int age;

  /// Profil görseli; şimdilik emoji, ileride fotoğraf URL'si.
  final String avatar;

  /// Çocuk cihazını bu profile bağlamak için kullanılan kod.
  final String pairingCode;

  /// İlgi alanları (ör. trenler, hayvanlar); içerik kişiselleştirmede kullanılır.
  final List<String> interests;

  /// Çocuk Yardım'a basıp ebeveyne internetten ulaşamazsa aranacak numara
  /// (E.164). Ebeveyn girer; çocuğun cihazı da okuyabilsin diye burada durur.
  final String? helpPhone;

  final ChildSettings settings;

  ChildProfile copyWith({
    String? name,
    int? age,
    String? avatar,
    List<String>? interests,
    String? helpPhone,
    ChildSettings? settings,
  }) {
    return ChildProfile(
      id: id,
      parentIds: parentIds,
      name: name ?? this.name,
      age: age ?? this.age,
      avatar: avatar ?? this.avatar,
      pairingCode: pairingCode,
      interests: interests ?? this.interests,
      helpPhone: helpPhone ?? this.helpPhone,
      settings: settings ?? this.settings,
    );
  }

  Map<String, dynamic> toMap() => {
    'parentIds': parentIds,
    'name': name,
    'age': age,
    'avatar': avatar,
    'pairingCode': pairingCode,
    'interests': interests,
    'helpPhone': helpPhone,
    'settings': settings.toMap(),
  };

  factory ChildProfile.fromMap(String id, Map<String, dynamic> map) {
    return ChildProfile(
      id: id,
      parentIds: List<String>.from(map['parentIds'] as List),
      name: map['name'] as String,
      age: map['age'] as int,
      avatar: map['avatar'] as String,
      pairingCode: map['pairingCode'] as String,
      interests: List<String>.from(map['interests'] as List? ?? const []),
      helpPhone: map['helpPhone'] as String?,
      settings: ChildSettings.fromMap(
        Map<String, dynamic>.from(map['settings'] as Map? ?? const {}),
      ),
    );
  }
}
