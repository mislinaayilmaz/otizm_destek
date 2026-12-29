import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/firebase/firestore_communication_repository.dart';
import 'package:otizm_destek/backend/firebase/firestore_refs.dart';
import 'package:otizm_destek/backend/models/emergency_alert.dart';

/// Yardım çağrısının Firestore'daki biçimi (kurallar bu alanlara göre yazıldı).
void main() {
  late FirebaseFirestore db;
  late FirestoreCommunicationRepository calls;

  setUp(() {
    db = FakeFirebaseFirestore();
    calls = FirestoreCommunicationRepository(FirestoreRefs(db));
  });

  test('çağrı hemen döner, "gönderildi" bilgisi belgeye yazılmaz', () async {
    final alert = await calls.raiseAlert('c1', latitude: 41, longitude: 29);
    expect(alert.sent, isFalse, reason: 'sunucu henüz onaylamadı');
    await pumpEventQueue();

    final doc = await db.doc('children/c1/alerts/${alert.id}').get();
    expect(doc.data()!['status'], 'active');
    expect(doc.data()!.containsKey('sent'), isFalse);
  });

  test('açık çağrılar en yenisi başta gelir, iptal edilen gelmez', () async {
    final alerts = db.collection('children/c1/alerts');
    for (final (id, status, at) in [
      ('eski', 'acknowledged', 1000),
      ('yeni', 'active', 3000),
      ('iptal', 'cancelled', 2000),
    ]) {
      await alerts.doc(id).set({
        'status': status,
        'createdAt': at,
        'updatedAt': at,
        'latitude': null,
        'longitude': null,
      });
    }
    final open = await calls.watchOpenAlerts('c1').first;
    expect([for (final a in open) a.id], ['yeni', 'eski']);
    expect(open.first.status, AlertStatus.active);
  });
}
