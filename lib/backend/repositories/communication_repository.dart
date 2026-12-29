import 'dart:typed_data';

import 'package:otizm_destek/backend/models/emergency_alert.dart';
import 'package:otizm_destek/backend/models/voice_message.dart';

/// Ebeveyn ile çocuk arasındaki anlık iletişim: telsiz ve acil yardım çağrısı.
abstract class CommunicationRepository {
  // --- Telsiz ---

  /// Son mesajlar, eskiden yeniye.
  Stream<List<VoiceMessage>> watchVoiceMessages(String childId);

  Future<void> sendVoiceMessage(
    String childId, {
    required MessageSender from,
    required Uint8List audio,
    required int durationMs,
  });

  Future<void> markHeard(String childId, String messageId);

  // --- Acil yardım ---

  /// Henüz kapanmamış (aktif veya görülmüş) çağrılar, en yenisi başta.
  Stream<List<EmergencyAlert>> watchOpenAlerts(String childId);

  Stream<EmergencyAlert?> watchAlert(String childId, String alertId);

  /// Çağrıyı oluşturur ve internet yokken de hemen döner; çağrının telefondan
  /// çıkıp çıkmadığı [watchAlert] ile izlenir ([EmergencyAlert.sent]).
  Future<EmergencyAlert> raiseAlert(
    String childId, {
    double? latitude,
    double? longitude,
  });

  Future<void> updateAlertStatus(
    String childId,
    String alertId,
    AlertStatus status,
  );
}
