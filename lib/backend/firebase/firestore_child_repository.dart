import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/child_repository.dart';
import 'package:otizm_destek/backend/utils/app_exception.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';
import 'package:otizm_destek/backend/utils/read_map.dart';
import 'package:otizm_destek/l10n/app_strings.dart';

import 'firestore_refs.dart';

class FirestoreChildRepository implements ChildRepository {
  FirestoreChildRepository(this._refs, this._currentUid, this._strings);

  final FirestoreRefs _refs;

  /// Bu telefondaki oturumun kimliği. Çocuğun telefonunda ebeveyn hesabı
  /// yoktur; oturum yoksa anonim oturum açılır.
  final Future<String> Function() _currentUid;

  /// Hata mesajları, telefonda o an seçili dilde.
  final AppStrings Function() _strings;

  @override
  Stream<List<ChildProfile>> watchChildren(String parentId) => _refs.children
      .where('parentIds', arrayContains: parentId)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            ?ChildProfile.tryFromMap(doc.id, doc.data()),
        ],
      );

  @override
  Stream<ChildProfile?> watchChild(String childId) => _refs
      .child(childId)
      .snapshots()
      .map(
        (doc) =>
            doc.exists ? ChildProfile.tryFromMap(doc.id, doc.data()!) : null,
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
      interests: interests,
    );
    await doc.set(child.toMap());
    return child;
  }

  @override
  Future<void> updateProfile(
    String childId, {
    required String name,
    required int age,
    required String avatar,
    required List<String> interests,
  }) => _refs.child(childId).update({
    'name': name.trim(),
    'age': age,
    'avatar': avatar,
    'interests': interests,
  });

  @override
  Future<void> updateSettings(String childId, ChildSettings settings) =>
      _refs.child(childId).update({'settings': settings.toMap()});

  @override
  Future<void> updatePlaces(String childId, List<SavedPlace> places) =>
      _refs.child(childId).update({
        'places': [for (final place in places) place.toMap()],
      });

  @override
  Future<void> updateHelpPhone(String childId, String phone) =>
      _refs.child(childId).update({'helpPhone': phone});

  @override
  Future<PairingCode> createPairingCode(String childId) async {
    final parentId = await _currentUid();
    // Başka bir ailenin eski kodu aynı sayıya denk gelirse kurallar yazmayı
    // reddeder; o zaman yeni bir sayı denenir.
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = IdGenerator.pairingCode();
      try {
        await _refs.pairingCodes.doc(code).set({
          'childId': childId,
          'parentId': parentId,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return PairingCode(code, DateTime.now().add(PairingCode.lifetime));
      } on FirebaseException catch (e) {
        if (e.code != 'permission-denied') rethrow;
      }
    }
    throw AppException(_strings().pairingCodeFailed);
  }

  /// Telefon, `children/{id}/devices/{uid}` belgesine onaysız olarak kendini
  /// yazar ve aynı işlemde kodu "kullanıldı" yapar. Güvenlik kuralları bu
  /// belgeye bakar: ebeveyn onaylayana kadar telefon hiçbir veriyi göremez.
  @override
  Future<PairingRequest?> requestPairing(String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return null;
    try {
      final uid = await _currentUid();
      final codeRef = _refs.pairingCodes.doc(trimmed);
      final codeData = (await codeRef.get()).data();
      final childId = codeData?.read<String>('childId');
      if (childId == null || codeData!.containsKey('usedBy')) return null;

      final checkNumber = IdGenerator.checkNumber();
      final batch = codeRef.firestore.batch()
        ..update(codeRef, {'usedBy': uid})
        ..set(_refs.devices(childId).doc(uid), {
          'code': trimmed,
          'pairedAt': _now(),
          'approved': false,
          'check': checkNumber,
        });
      await batch.commit();
      return PairingRequest(childId: childId, checkNumber: checkNumber);
    } on FirebaseException catch (e) {
      // Kurallar süresi dolmuş kodu okutmaz.
      if (e.code == 'permission-denied') return null;
      debugPrint('Eşleştirme: $e');
      throw AppException(_strings().connectionFailed);
    }
  }

  @override
  Stream<PairingState> watchPairing(String childId) async* {
    final uid = await _currentUid();
    yield* _refs
        .devices(childId)
        .doc(uid)
        .snapshots(includeMetadataChanges: true)
        // Önbellekte olmaması "kaldırıldı" demek değildir; sunucu söylemeli.
        .where((doc) => doc.exists || !doc.metadata.isFromCache)
        .map((doc) {
          final data = doc.data();
          if (data == null) return PairingState.removed;
          return _isApproved(data)
              ? PairingState.approved
              : PairingState.waiting;
        })
        .distinct();
  }

  /// Onay adımından önce bağlanmış telefonlarda bu alan yoktur.
  bool _isApproved(Map<String, dynamic> device) =>
      device.read<bool>('approved') ?? true;

  @override
  Stream<List<ChildDevice>> watchDevices(String childId) => _refs
      .devices(childId)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            ChildDevice(
              id: doc.id,
              approved: _isApproved(doc.data()),
              pairedAt: doc.data().readTime('pairedAt') ?? DateTime.now(),
              checkNumber: doc.data().read<String>('check'),
            ),
        ],
      );

  @override
  Future<void> approveDevice(String childId, String deviceId) async {
    final device = _refs.devices(childId).doc(deviceId);
    final code = (await device.get()).data()?.read<String>('code');
    final batch = device.firestore.batch()..update(device, {'approved': true});
    if (code != null) batch.delete(_refs.pairingCodes.doc(code));
    await batch.commit();
  }

  @override
  Future<void> removeDevice(String childId, [String? deviceId]) async =>
      _refs.devices(childId).doc(deviceId ?? await _currentUid()).delete();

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
    List<PlaceEvent>? placeEvents,
  }) {
    final now = _now();
    return _mergeStatus(childId, {
      'latitude': latitude,
      'longitude': longitude,
      'locationAccuracyM': accuracyM,
      'locationUpdatedAt': now,
      'lastSeenAt': now,
      if (placeEvents != null)
        'placeEvents': [for (final event in placeEvents) event.toMap()],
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
}
