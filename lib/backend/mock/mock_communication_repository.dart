import 'dart:typed_data';

import 'package:otizm_destek/backend/models/emergency_alert.dart';
import 'package:otizm_destek/backend/models/voice_message.dart';
import 'package:otizm_destek/backend/repositories/communication_repository.dart';
import 'package:otizm_destek/backend/utils/id_generator.dart';

import 'mock_database.dart';

class MockCommunicationRepository implements CommunicationRepository {
  MockCommunicationRepository(this._db);

  static const _historyLimit = 30;

  final MockDatabase _db;

  @override
  Stream<List<VoiceMessage>> watchVoiceMessages(String childId) =>
      _db.watch(() {
        final all = [...?_db.voiceMessages[childId]]
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        return all.length <= _historyLimit
            ? all
            : all.sublist(all.length - _historyLimit);
      });

  @override
  Future<void> sendVoiceMessage(
    String childId, {
    required MessageSender from,
    required Uint8List audio,
    required int durationMs,
  }) async {
    _db.voiceMessages
        .putIfAbsent(childId, () => [])
        .add(
          VoiceMessage(
            id: IdGenerator.id('voice'),
            childId: childId,
            from: from,
            audio: audio,
            durationMs: durationMs,
            createdAt: DateTime.now(),
          ),
        );
    _db.notifyChanged();
  }

  @override
  Future<void> markHeard(String childId, String messageId) async {
    final list = _db.voiceMessages[childId];
    if (list == null) return;
    _db.voiceMessages[childId] = [
      for (final m in list) m.id == messageId ? m.copyWith(heard: true) : m,
    ];
    _db.notifyChanged();
  }

  @override
  Stream<List<EmergencyAlert>> watchOpenAlerts(String childId) => _db.watch(
    () => [
      for (final a in [...?_db.alerts[childId]].reversed)
        if (a.status != AlertStatus.cancelled) a,
    ],
  );

  @override
  Stream<EmergencyAlert?> watchAlert(String childId, String alertId) =>
      _db.watch(() {
        for (final a in _db.alerts[childId] ?? const <EmergencyAlert>[]) {
          if (a.id == alertId) return a;
        }
        return null;
      });

  @override
  Future<EmergencyAlert> raiseAlert(
    String childId, {
    double? latitude,
    double? longitude,
  }) async {
    final alert = EmergencyAlert(
      id: IdGenerator.id('alert'),
      childId: childId,
      status: AlertStatus.active,
      createdAt: DateTime.now(),
      latitude: latitude,
      longitude: longitude,
    );
    _db.alerts.putIfAbsent(childId, () => []).add(alert);
    _db.notifyChanged();
    return alert;
  }

  @override
  Future<void> updateAlertStatus(
    String childId,
    String alertId,
    AlertStatus status,
  ) async {
    final list = _db.alerts[childId];
    if (list == null) return;
    _db.alerts[childId] = [
      for (final a in list) a.id == alertId ? a.copyWith(status: status) : a,
    ];
    _db.notifyChanged();
  }
}
