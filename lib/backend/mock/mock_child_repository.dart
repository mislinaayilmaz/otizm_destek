import 'package:otizm_destek/backend/models/models.dart';
import 'package:otizm_destek/backend/repositories/child_repository.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

import 'mock_database.dart';

class MockChildRepository implements ChildRepository {
  MockChildRepository(this._db);

  final MockDatabase _db;

  @override
  Stream<List<ChildProfile>> watchChildren(String parentId) => _db.watch(
    () => [
      for (final child in _db.children.values)
        if (child.parentIds.contains(parentId)) child,
    ],
  );

  @override
  Stream<ChildProfile?> watchChild(String childId) =>
      _db.watch(() => _db.children[childId]);

  @override
  Future<ChildProfile> addChild({
    required String parentId,
    required String name,
    required int age,
    required String avatar,
    List<String> interests = const [],
  }) async {
    final child = ChildProfile(
      id: IdGenerator.id('child'),
      parentIds: [parentId],
      name: name.trim(),
      age: age,
      avatar: avatar,
      interests: interests,
    );
    _db.children[child.id] = child;
    _db.statuses[child.id] = ChildStatus(childId: child.id);
    _db.notifyChanged();
    return child;
  }

  @override
  Future<void> updateProfile(
    String childId, {
    required String name,
    required int age,
    required String avatar,
    required List<String> interests,
  }) async {
    final child = _db.children[childId];
    if (child == null) return;
    _db.children[childId] = child.copyWith(
      name: name.trim(),
      age: age,
      avatar: avatar,
      interests: interests,
    );
    _db.notifyChanged();
  }

  @override
  Future<void> updateSettings(String childId, ChildSettings settings) async {
    final child = _db.children[childId];
    if (child == null) return;
    _db.children[childId] = child.copyWith(settings: settings);
    _db.notifyChanged();
  }

  @override
  Future<void> updatePlaces(String childId, List<SavedPlace> places) async {
    final child = _db.children[childId];
    if (child == null) return;
    _db.children[childId] = child.copyWith(places: places);
    _db.notifyChanged();
  }

  @override
  Future<void> updateHelpPhone(String childId, String phone) async {
    final child = _db.children[childId];
    if (child == null) return;
    _db.children[childId] = child.copyWith(helpPhone: phone);
    _db.notifyChanged();
  }

  @override
  Future<PairingCode> createPairingCode(String childId) async {
    final code = IdGenerator.pairingCode();
    _db.pairingCodes[code] = childId;
    return PairingCode(code, DateTime.now().add(PairingCode.lifetime));
  }

  @override
  Future<PairingRequest?> requestPairing(String code) async {
    final trimmed = code.trim();
    final childId = _db.pairingCodes[trimmed];
    if (childId == null) return null;
    if (trimmed != MockDatabase.demoPairingCode) {
      _db.pairingCodes.remove(trimmed);
    }
    final device = ChildDevice(
      id: MockDatabase.thisDeviceId,
      approved: _db.autoApproveDevices,
      pairedAt: DateTime.now(),
      checkNumber: IdGenerator.checkNumber(),
    );
    _db.removedDevices.remove('$childId/${device.id}');
    (_db.devices[childId] ??= {})[device.id] = device;
    _db.notifyChanged();
    return PairingRequest(childId: childId, checkNumber: device.checkNumber!);
  }

  @override
  Stream<PairingState> watchPairing(String childId) => _db.watch(() {
    const id = MockDatabase.thisDeviceId;
    if (_db.removedDevices.contains('$childId/$id')) {
      return PairingState.removed;
    }
    return _db.devices[childId]?[id]?.approved ?? true
        ? PairingState.approved
        : PairingState.waiting;
  }).distinct();

  @override
  Stream<List<ChildDevice>> watchDevices(String childId) =>
      _db.watch(() => [...?_db.devices[childId]?.values]);

  @override
  Future<void> approveDevice(String childId, String deviceId) async {
    _db.devices[childId]?.update(deviceId, (device) => device.approve());
    _db.notifyChanged();
  }

  @override
  Future<void> removeDevice(String childId, [String? deviceId]) async {
    final id = deviceId ?? MockDatabase.thisDeviceId;
    _db.devices[childId]?.remove(id);
    _db.removedDevices.add('$childId/$id');
    _db.notifyChanged();
  }

  @override
  Stream<ChildStatus> watchStatus(String childId) =>
      _db.watch(() => _status(childId));

  @override
  Future<void> setCurrentActivity(
    String childId,
    ActivityType? activity,
  ) async {
    _db.statuses[childId] = _status(childId).copyWith(
      currentActivity: activity,
      clearActivity: activity == null,
      lastSeenAt: DateTime.now(),
    );
    _db.notifyChanged();
  }

  @override
  Future<void> updateLocation(
    String childId,
    double latitude,
    double longitude, {
    double? accuracyM,
    List<PlaceEvent>? placeEvents,
  }) async {
    final now = DateTime.now();
    _db.statuses[childId] = _status(childId).copyWith(
      latitude: latitude,
      longitude: longitude,
      locationAccuracyM: accuracyM,
      locationUpdatedAt: now,
      lastSeenAt: now,
      placeEvents: placeEvents,
    );
    _db.notifyChanged();
  }

  @override
  Future<void> reportLocationState(
    String childId, {
    required LocationAccess access,
    required bool? precise,
    required bool sharedPhone,
  }) async {
    _db.statuses[childId] = _status(childId).withLocationState(
      access: access,
      precise: precise,
      sharedPhone: sharedPhone,
    );
    _db.notifyChanged();
  }

  @override
  Future<void> addStars(String childId, int count) async {
    final status = _status(childId);
    _db.statuses[childId] = status.copyWith(stars: status.stars + count);
    _db.notifyChanged();
  }

  ChildStatus _status(String childId) =>
      _db.statuses[childId] ?? ChildStatus(childId: childId);
}
