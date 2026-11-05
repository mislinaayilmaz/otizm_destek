class ParentUser {
  const ParentUser({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
  });

  final String id;
  final String name;
  final String email;

  /// SMS koduyla doğrulanmış telefon (E.164, ör. +905551234567); şifre
  /// sıfırlamada kullanılır. Doğrulanmadan kaydedilmez.
  final String? phone;

  ParentUser copyWith({String? name, String? email, String? phone}) =>
      ParentUser(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
      );

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'phone': phone,
  };

  factory ParentUser.fromMap(String id, Map<String, dynamic> map) {
    return ParentUser(
      id: id,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String?,
    );
  }
}
