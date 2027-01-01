import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/firebase/firestore_child_repository.dart';
import 'package:otizm_destek/backend/firebase/firestore_refs.dart';
import 'package:otizm_destek/backend/models/models.dart';

import '../support/texts.dart';

/// Eşleştirmenin Firestore'daki biçimi. Kimin neyi yazabildiğini
/// firebase/test/kural_testi.py dener.
void main() {
  late FirebaseFirestore db;
  late FirestoreChildRepository parent;
  late FirestoreChildRepository phone;

  setUp(() async {
    db = FakeFirebaseFirestore();
    parent = FirestoreChildRepository(
      FirestoreRefs(db),
      () async => 'anne',
      () => turkish,
    );
    phone = FirestoreChildRepository(
      FirestoreRefs(db),
      () async => 'telefon',
      () => turkish,
    );
    await db.doc('children/c1').set({
      'parentIds': ['anne'],
      'name': 'Ada',
      'age': 7,
      'avatar': '🦊',
    });
  });

  Future<Map<String, dynamic>?> read(String path) async =>
      (await db.doc(path).get()).data();

  test('kod çocuğa ve onu isteyen ebeveyne bağlıdır', () async {
    final code = await parent.createPairingCode('c1');
    expect(code.code, matches(RegExp(r'^\d{6}$')));
    expect(code.expiresAt.isAfter(DateTime.now()), isTrue);
    final doc = await read('pairingCodes/${code.code}');
    expect(doc, containsPair('childId', 'c1'));
    expect(doc, containsPair('parentId', 'anne'));
    expect(doc!['createdAt'], isA<Timestamp>());
  });

  test('telefon istek açar, ebeveyn onaylayana kadar bekler', () async {
    final code = await parent.createPairingCode('c1');
    final request = (await phone.requestPairing(code.code))!;
    expect(request.childId, 'c1');
    expect(request.checkNumber, matches(RegExp(r'^\d{2}$')));

    final devices = await parent.watchDevices('c1').first;
    expect(devices.single.approved, isFalse);
    expect(devices.single.checkNumber, request.checkNumber);
    expect(await phone.watchPairing('c1').first, PairingState.waiting);

    await parent.approveDevice('c1', devices.single.id);
    expect(await phone.watchPairing('c1').first, PairingState.approved);
    expect(
      await read('pairingCodes/${code.code}'),
      isNull,
      reason: 'kod bir daha kullanılamaz',
    );
  });

  test('kod ikinci bir telefonda işe yaramaz', () async {
    final code = await parent.createPairingCode('c1');
    await phone.requestPairing(code.code);
    final other = FirestoreChildRepository(
      FirestoreRefs(db),
      () async => 'baska',
      () => turkish,
    );
    expect(await other.requestPairing(code.code), isNull);
  });

  test('yanlış kod', () async {
    expect(await phone.requestPairing('000000'), isNull);
    expect(await phone.requestPairing(' '), isNull);
  });

  test('ebeveyn reddeder veya telefonu kaldırır', () async {
    final code = await parent.createPairingCode('c1');
    await phone.requestPairing(code.code);
    await parent.removeDevice('c1', 'telefon');
    expect(await phone.watchPairing('c1').first, PairingState.removed);
    expect(await parent.watchDevices('c1').first, isEmpty);
  });

  test('onay adımından önce bağlanmış telefon onaylı sayılır', () async {
    await db.doc('children/c1/devices/telefon').set({
      'code': '111111',
      'pairedAt': 1,
    });
    expect(await phone.watchPairing('c1').first, PairingState.approved);
    expect((await parent.watchDevices('c1').first).single.approved, isTrue);
  });
}
