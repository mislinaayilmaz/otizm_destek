import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/firebase/firestore_child_repository.dart';
import 'package:otizm_destek/backend/firebase/firestore_refs.dart';
import 'package:otizm_destek/backend/models/models.dart';

import '../support/texts.dart';

void main() {
  test(
    'profil düzenlemesi ayarlara, yerlere ve ebeveynlere dokunmaz',
    () async {
      final db = FakeFirebaseFirestore();
      const child = ChildProfile(
        id: 'c1',
        parentIds: ['anne', 'baba'],
        name: 'Deniz',
        age: 6,
        avatar: '🦊',
        interests: ['Trenler'],
        helpPhone: '+905551234567',
        settings: ChildSettings(dailyLimitMinutes: 45),
        places: [
          SavedPlace(id: 'ev', name: 'Ev', latitude: 41, longitude: 29), //
        ],
      );
      await db.doc('children/c1').set(child.toMap());

      await FirestoreChildRepository(
        FirestoreRefs(db),
        () async => 'anne',
        () => turkish,
      ).updateProfile(
        'c1',
        name: ' Deniz Su ',
        age: 7,
        avatar: '🐼',
        interests: ['Trenler', 'Uzay'],
      );

      final saved = (await db.doc('children/c1').get()).data()!;
      expect(
        saved,
        child
            .copyWith(
              name: 'Deniz Su',
              age: 7,
              avatar: '🐼',
              interests: ['Trenler', 'Uzay'],
            )
            .toMap(),
      );
    },
  );
}
