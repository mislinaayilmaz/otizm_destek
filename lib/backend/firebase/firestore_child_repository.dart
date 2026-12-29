import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/child_repository.dart';
import 'package:otizm_destek/backend/utils/app_exception.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

import 'firestore_refs.dart';

class FirestoreChildRepository implements ChildRepository {
  FirestoreChildRepository(this._refs, this._auth);

  final FirestoreRefs _refs;
  final FirebaseAuth _auth;

  @override
  Stream<List<ChildProfile>> watchChildren(String parentId) => _refs.children
      .where('parentIds', arrayContains: parentId)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            ChildProfile.fromMap(doc.id, doc.data()),
        ],
      );

  @override
  Stream<ChildProfile?> watchChild(String childId) => _refs
      .child(childId)
      .snapshots()
      .map(
        (doc) => doc.exists ? ChildProfile.fromMap(doc.id, doc.data()!) : null,
      );

  @override
  Future<ChildProfile> addChild({
    required String parentId,
    required String name,
    required int age,
    required String avatar,
    List<String> interests = const [],
  }) async {
    final doc = _refs.children.doc();
    final child = ChildProfile(
      id: doc.id,
      parentIds: [parentId],
      name: name.trim(),
      age: age,
      avatar: avatar,
      pairingCode: await _unusedPairingCode(),
      interests: interests,
    );
    // Sıra önemli: kurallar kodu yalnızca çocuğun ebeveyninin yazmasına izin verir.
    await doc.set(child.toMap());
    await _refs.pairingCodes.doc(child.pairingCode).set({
      'childId': child.id,
      'parentId': parentId,
    });
    return child;
  }

  @override
  Future<void> updateSettings(String childId, ChildSettings settings) =>
      _refs.child(childId).update({'settings': settings.toMap()});

  @override
  Future<void> updateHelpPhone(String childId, String phone) =>
      _refs.child(childId).update({'helpPhone': phone});

  /// Çocuk cihazı ebeveyn hesabıyla giriş yapmaz; anonim oturum açar ve
  /// `children/{id}/devices/{uid}` belgesine kendini kaydeder. Güvenlik
  /// kuralları bu belgeye bakarak cihaza yalnızca o çocuğun verisini açar.
  @override
  Future<String?> pairDevice(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return null;
    try {
      final user = _auth.currentUser ?? (await _auth.signInAnonymously()).user!;
      final codeDoc = await _refs.pairingCodes.doc(trimmed).get();
      if (!codeDoc.exists) return null;

      final childId = codeDoc.data()!['childId'] as String;
      final device = _refs.devices(childId).doc(user.uid);
      // Aynı cihaz daha önce eşleşmişse (ör. uygulama verisi silindi ama
      // anonim oturum anahtar zincirinde kaldı) kayıt zaten vardır. Kurallar
      // yalnızca ilk kayda izin verdiği için yeniden yazmak reddedilir.
      if (!(await device.get()).exists) {
        await device.set({
          'code': trimmed,
          'pairedAt': DateTime.now().millisecondsSinceEpoch,
        });
      }
      return childId;
    } on FirebaseException catch (e) {
      throw AppException('Eşleştirme yapılamadı (${e.code}).');
    }
  }

  @override
  Stream<ChildStatus> watchStatus(String childId) => _refs
      .status(childId)
      .snapshots()
      .map(
        (doc) => doc.exists
            ? ChildStatus.fromMap(childId, doc.data()!)
            : ChildStatus(childId: childId),
      );

  @override
  Future<void> setCurrentActivity(String childId, ActivityType? activity) =>
      _mergeStatus(childId, {
        'currentActivity': activity?.name,
        'lastSeenAt': _now(),
      });

  @override
  Future<void> updateLocation(
    String childId,
    double latitude,
    double longitude, {
    double? accuracyM,
  }) {
    final now = _now();
    return _mergeStatus(childId, {
      'latitude': latitude,
      'longitude': longitude,
      'locationAccuracyM': accuracyM,
      'locationUpdatedAt': now,
      'lastSeenAt': now,
    });
  }

  @override
  Future<void> reportLocationState(
    String childId, {
    required LocationAccess access,
    required bool? precise,
    required bool sharedPhone,
  }) => _mergeStatus(childId, {
    'locationPermission': access.name,
    'locationPrecise': precise,
    'sharedPhone': sharedPhone,
  });

  @override
  Future<void> addStars(String childId, int count) =>
      _mergeStatus(childId, {'stars': FieldValue.increment(count)});

  Future<void> _mergeStatus(String childId, Map<String, dynamic> data) =>
      _refs.status(childId).set(data, SetOptions(merge: true));

  int _now() => DateTime.now().millisecondsSinceEpoch;

  /// Başka bir çocuğa verilmemiş bir eşleştirme kodu üretir.
  Future<String> _unusedPairingCode() async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = IdGenerator.pairingCode();
      final existing = await _refs.pairingCodes.doc(code).get();
      if (!existing.exists) return code;
    }
    throw const AppException('Eşleştirme kodu üretilemedi, tekrar deneyin.');
  }
}
