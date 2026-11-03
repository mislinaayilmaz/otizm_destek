class ParentUser {
  const ParentUser({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  Map<String, dynamic> toMap() => {'name': name, 'email': email};

  factory ParentUser.fromMap(String id, Map<String, dynamic> map) {
    return ParentUser(
      id: id,
      name: map['name'] as String,
      email: map['email'] as String,
    );
  }
}
