import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import 'package:otizm_destek/backend/models/emergency_alert.dart';
import 'package:otizm_destek/backend/models/voice_message.dart';
import 'package:otizm_destek/backend/repositories/communication_repository.dart';
import 'package:otizm_destek/backend/utils/read_map.dart';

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
          for (final doc in snapshot.docs.reversed) ?_voiceFrom(childId, doc),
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
      .snapshots(includeMetadataChanges: true)
      .map(
        (snapshot) =>
            [for (final doc in snapshot.docs) _alertFrom(childId, doc)]
              ..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
      );

  @override
  Stream<EmergencyAlert?> watchAlert(String childId, String alertId) => _refs
      .alerts(childId)
      .doc(alertId)
      .snapshots(includeMetadataChanges: true)
      .map((doc) => doc.exists ? _alertFrom(childId, doc) : null);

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
      sent: false,
    );
    // Beklenmez: internet yokken set() bağlantı gelene kadar bitmez. Firestore
    // çağrıyı telefonda saklar ve bağlantı gelince kendiliğinden gönderir.
    doc.set(alert.toMap()).catchError((Object e) {
      debugPrint('Yardım çağrısı yazılamadı: $e');
    });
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

  /// Sunucunun henüz onaylamadığı yazma "gönderilmedi" sayılır.
  EmergencyAlert _alertFrom(
    String childId,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => EmergencyAlert.fromMap(
    doc.id,
    childId,
    doc.data()!,
    sent: !doc.metadata.hasPendingWrites,
  );

  /// Okunamayan mesaj için `null`; listenin geri kalanı görünür.
  VoiceMessage? _voiceFrom(
    String childId,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final from = MessageSender.values.asNameMap()[data['from']];
    final audio = data.read<Blob>('audio');
    final createdAt = data.readTime('createdAt');
    if (from == null || audio == null || createdAt == null) return null;
    return VoiceMessage(
      id: doc.id,
      childId: childId,
      from: from,
      audio: audio.bytes,
      durationMs: data.read<int>('durationMs') ?? 0,
      createdAt: createdAt,
      heard: data.read<bool>('heard') ?? false,
    );
  }
}
