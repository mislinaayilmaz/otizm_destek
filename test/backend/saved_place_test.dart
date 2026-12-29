import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/models/models.dart';

void main() {
  const place = SavedPlace(
    id: 'ev',
    name: 'Ev',
    latitude: 40.99,
    longitude: 29.03,
    radiusM: 200,
    notifyEnter: true,
    lockOutside: true,
  );

  test('çocuk belgesine yazılıp geri okunur', () {
    const child = ChildProfile(
      id: 'c1',
      parentIds: ['p1'],
      name: 'Deniz',
      age: 6,
      avatar: '🦊',
      places: [place],
    );
    final read = ChildProfile.tryFromMap('c1', child.toMap())!;
    expect(read.places, [place]);
  });

  test('eski çocuk belgesinde yer yoktur; bozuk yer atlanır', () {
    final old = ChildProfile.tryFromMap('c1', {
      'parentIds': ['p1'],
      'name': 'Deniz',
    })!;
    expect(old.places, isEmpty);

    final broken = ChildProfile.tryFromMap('c1', {
      'parentIds': ['p1'],
      'name': 'Deniz',
      'places': [
        {'id': 'x', 'name': 'Konumsuz'},
        'metin',
        {'id': 'y', 'name': 'Uzak', 'latitude': 400, 'longitude': 0},
        place.toMap(),
      ],
    })!;
    expect(broken.places, [place]);
  });

  test('durum belgesindeki olaylar okunur, bozuk olay atlanır', () {
    final event = PlaceEvent(
      kind: PlaceEventKind.left,
      at: DateTime(2026, 12, 29, 14, 5),
      placeId: 'ev',
      placeName: 'Ev',
    );
    final status = ChildStatus.fromMap('c1', {
      'placeEvents': [
        event.toMap(),
        {'kind': 'uçtu', 'at': 5},
        7,
      ],
    });
    expect(status.placeEvents.single.kind, PlaceEventKind.left);
    expect(status.placeEvents.single.at, event.at);
    expect(status.placeEvents.single.placeName, 'Ev');
  });
}
