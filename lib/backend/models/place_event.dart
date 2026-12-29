import 'package:otizm_destek/backend/utils/read_map.dart';

enum PlaceEventKind {
  /// Kayıtlı bir yerden çıktı.
  left,

  /// Kayıtlı bir yere girdi.
  entered,

  /// Kayıtlı yerlerin dışında, son haberden beri belirgin biçimde yer değiştirdi.
  moved,
}

/// Çocuğun telefonunun fark ettiği konum olayı; ebeveyne bununla haber verilir.
class PlaceEvent {
  const PlaceEvent({
    required this.kind,
    required this.at,
    this.placeId,
    this.placeName,
    this.distanceM,
  });

  final PlaceEventKind kind;
  final DateTime at;

  /// Girilen veya çıkılan yer; [PlaceEventKind.moved] için `null`.
  final String? placeId;

  /// Yer sonradan silinse de listede adı görünsün.
  final String? placeName;

  /// [PlaceEventKind.moved]: son haberden beri kuş uçuşu mesafe.
  final int? distanceM;

  Map<String, dynamic> toMap() => {
    'kind': kind.name,
    'at': at.millisecondsSinceEpoch,
    'placeId': ?placeId,
    'placeName': ?placeName,
    'distanceM': ?distanceM,
  };

  static PlaceEvent? tryFromMap(Map<String, dynamic> map) {
    final kind = PlaceEventKind.values.asNameMap()[map.read<String>('kind')];
    final at = map.readTime('at');
    if (kind == null || at == null) return null;
    return PlaceEvent(
      kind: kind,
      at: at,
      placeId: map.read<String>('placeId'),
      placeName: map.read<String>('placeName'),
      distanceM: map.read<int>('distanceM'),
    );
  }
}
