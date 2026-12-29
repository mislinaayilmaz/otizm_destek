/// Veritabanından gelen belgeyi güvenle okur: türü beklenenden farklı olan
/// alan `null` sayılır. Tek bir bozuk alan ekranı kilitlemesin.
extension ReadMap on Map<String, dynamic> {
  T? read<T>(String key) {
    final value = this[key];
    return value is T ? value : null;
  }

  double? readDouble(String key) => read<num>(key)?.toDouble();

  /// Milisaniye olarak saklanan zaman.
  DateTime? readTime(String key) {
    final value = read<int>(key);
    return value == null ? null : DateTime.fromMillisecondsSinceEpoch(value);
  }

  /// Tam sayı aralık dışındaysa `null`.
  int? readInt(String key, {required int min, required int max}) {
    final value = read<int>(key);
    return value == null || value < min || value > max ? null : value;
  }

  Map<String, dynamic>? readMap(String key) {
    final value = read<Map<dynamic, dynamic>>(key);
    return value == null
        ? null
        : {for (final entry in value.entries) '${entry.key}': entry.value};
  }

  /// Liste içindeki belgeler; belge olmayan öğeler atlanır.
  List<Map<String, dynamic>> readMaps(String key) => [
    for (final item in read<List<dynamic>>(key) ?? const [])
      if (item is Map) Map<String, dynamic>.from(item),
  ];

  List<String> readStrings(String key) => [
    ...?read<List<dynamic>>(key)?.whereType<String>(),
  ];
}
