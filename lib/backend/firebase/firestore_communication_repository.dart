import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:otizm_destek/backend/models/emergency_alert.dart';
import 'package:otizm_destek/backend/models/voice_message.dart';
import 'package:otizm_destek/backend/repositories/communication_repository.dart';

import 'firestore_refs.dart';

class FirestoreCommunicationRepository implements CommunicationRepository {
  FirestoreCommunicationRepository(this._refs);

  static const _historyLimit = 30;

  final FirestoreRefs _refs;

  @override
  Stream<List<VoiceMessage>> watchVoiceMessages(String childId) => _refs
      .walkie(childId)
      .orderBy('createdAt', descending: true)
      .limit(_historyLimit)
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs.reversed) _voiceFrom(childId, doc),
        ],
      );

  @override
  Future<void> sendVoiceMessage(
    String childId, {
    required MessageSender from,
    required Uint8List audio,
    required int durationMs,
  }) => _refs.walkie(childId).add({
    'from': from.name,
    'audio': Blob(audio),
    'durationMs': durationMs,
    'createdAt': DateTime.now().millisecondsSinceEpoch,
    'heard': false,
  });

  @override
  Future<void> markHeard(String childId, String messageId) =>
      _refs.walkie(childId).doc(messageId).update({'heard': true});

  @override
  Stream<List<EmergencyAlert>> watchOpenAlerts(String childId) => _refs
      .alerts(childId)
      .where(
        'status',
        whereIn: [AlertStatus.active.name, AlertStatus.acknowledged.name],
      )
      .snapshots()
      .map(
        (snapshot) => [
          for (final doc in snapshot.docs)
            EmergencyAlert.fromMap(doc.id, childId, doc.data()),
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );

  @override
  Stream<EmergencyAlert?> watchAlert(String childId, String alertId) => _refs
      .alerts(childId)
      .doc(alertId)
      .snapshots()
      .map(
        (doc) => doc.exists
            ? EmergencyAlert.fromMap(doc.id, childId, doc.data()!)
            : null,
      );

  @override
  Future<EmergencyAlert> raiseAlert(
    String childId, {
    double? latitude,
    double? longitude,
  }) async {
    final doc = _refs.alerts(childId).doc();
    final alert = EmergencyAlert(
      id: doc.id,
      childId: childId,
      status: AlertStatus.active,
      createdAt: DateTime.now(),
      latitude: latitude,
      longitude: longitude,
    );
    await doc.set(alert.toMap());
    return alert;
  }

  @override
  Future<void> updateAlertStatus(
    String childId,
    String alertId,
    AlertStatus status,
  ) => _refs.alerts(childId).doc(alertId).update({
    'status': status.name,
    'updatedAt': DateTime.now().millisecondsSinceEpoch,
  });

  VoiceMessage _voiceFrom(
    String childId,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return VoiceMessage(
      id: doc.id,
      childId: childId,
      from: MessageSender.values.byName(data['from'] as String),
      audio: (data['audio'] as Blob).bytes,
      durationMs: data['durationMs'] as int,
      createdAt: DateTime.fromMillisecondsSinceEpoch(data['createdAt'] as int),
      heard: data['heard'] as bool? ?? false,
    );
  }
}
