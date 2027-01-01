import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/firebase/firestore_child_repository.dart';
import 'package:otizm_destek/backend/firebase/firestore_communication_repository.dart';
import 'package:otizm_destek/backend/firebase/firestore_refs.dart';
import 'package:otizm_destek/backend/firebase/firestore_schedule_repository.dart';
import 'package:otizm_destek/backend/models/models.dart';

import '../support/texts.dart';

/// Tek bir bozuk kayıt ebeveynin ekranını kilitlememeli.
void main() {
  late FirebaseFirestore db;
  late FirestoreRefs refs;
  late FirestoreChildRepository children;

  setUp(() {
    db = FakeFirebaseFirestore();
    refs = FirestoreRefs(db);
    children = FirestoreChildRepository(
      refs,
      () async => 'anne',
      () => turkish,
    );
  });

  test('bozuk durum alanları yok sayılır, sağlam olanlar okunur', () async {
    await db.doc('children/c1/live/status').set({
      'latitude': 'bozuk',
      'longitude': 29.0,
      'lastSeenAt': 'dün',
      'currentActivity': 42,
      'stars': 5,
    });
    final status = await children.watchStatus('c1').first;
    expect(status.stars, 5);
    expect(status.hasLocation, isFalse);
    expect(status.lastSeenAt, isNull);
    expect(status.currentActivity, isNull);
  });

  test('adı olmayan çocuk belgesi listeyi kilitlemez', () async {
    await db.doc('children/bozuk').set({
      'parentIds': ['anne'],
      'age': 'yedi',
    });
    await db.doc('children/c1').set({
      'parentIds': ['anne'],
      'name': 'Ada',
      'age': 7,
      'avatar': '🦊',
      'interests': ['tren', 5],
      'settings': {
        'allowedFromHour': 99,
        'allowedToHour': 'akşam',
        'dailyLimitMinutes': -5,
        'difficulty': 12,
        'enabledActivities': ['games', 7],
      },
    });
    final list = await children.watchChildren('anne').first;
    expect(list.map((c) => c.name), ['Ada']);
    final child = list.single;
    expect(child.interests, ['tren']);
    expect(child.settings.allowedFromHour, 7);
    expect(child.settings.allowedToHour, 21);
    expect(child.settings.dailyLimitMinutes, isNull);
    expect(child.settings.difficulty, 1);
    expect(child.settings.enabledActivities, contains(ActivityType.games));
  });

  test('yardım çağrısı bozuk alan yüzünden kaybolmaz', () async {
    await db.doc('children/c1/alerts/a1').set({
      'status': 'active',
      'createdAt': 'şimdi',
      'latitude': 'bozuk',
    });
    final alerts = await FirestoreCommunicationRepository(refs)
        .watchOpenAlerts('c1')
        .first;
    expect(alerts.single.isActive, isTrue);
    expect(alerts.single.hasLocation, isFalse);
  });

  test('bozuk program adımı ve ses mesajı atlanır', () async {
    final steps = db.collection('children/c1/schedule');
    await steps.add({'order': 0, 'emoji': 3});
    await steps.add({'order': 1, 'title': 'Uyan', 'emoji': '🌞'});
    final schedule = await FirestoreScheduleRepository(refs)
        .watchSchedule('c1')
        .first;
    expect(schedule.map((s) => s.title), ['Uyan']);

    await db.collection('children/c1/walkie').add({
      'from': 'uzaylı',
      'createdAt': 1,
    });
    expect(
      await FirestoreCommunicationRepository(refs)
          .watchVoiceMessages('c1')
          .first,
      isEmpty,
    );
  });
}
