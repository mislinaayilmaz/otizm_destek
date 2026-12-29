import 'package:otizm_destek/backend/models/emergency_alert.dart';

/// Yardım çağrısının çocuğa gösterilen durumu.
enum HelpStage {
  /// Çağrı gönderiliyor.
  sending,

  /// Çağrı telefondan çıkamadı (internet yok); bağlantı gelince gidecek.
  unreachable,

  /// Çağrı gitti, ebeveynin cevabı bekleniyor.
  delivered,

  /// Çağrı gitti ama bir süredir cevap yok.
  unanswered,

  /// Ebeveyn "Gördüm, geliyorum" dedi.
  coming,
}

/// Yardım çağrısının kuralları. Arayüzden bağımsız, saf fonksiyonlardır.
abstract final class HelpCallPolicy {
  /// Çağrı bu sürede gitmezse çocuğa başka bir yol gösterilir.
  static const sendTimeout = Duration(seconds: 8);

  /// Çağrı gittikten sonra bu sürede cevap gelmezse arama önerilir.
  static const answerTimeout = Duration(minutes: 1);

  /// Cevapsız çağrı bu süre boyunca "aynı çağrı"dır: Yardım'a tekrar girmek
  /// ikinci alarm göndermez. Daha uzun cevapsız kalırsa yeniden haber verilir.
  static const _waitingFor = Duration(minutes: 5);

  /// "Geliyorum" denmiş çağrı bu süre boyunca sürer; ebeveyn kapatmayı unutsa
  /// da çocuğun ekranında "Ailen geliyor" saatlerce kalmaz.
  static const _comingFor = Duration(minutes: 30);

  /// Süren çağrı. [open] açık çağrılardır, en yenisi başta.
  static EmergencyAlert? ongoing(List<EmergencyAlert> open, DateTime now) {
    if (open.isEmpty) return null;
    final newest = open.first;
    final limit = newest.isActive ? _waitingFor : _comingFor;
    return now.difference(newest.createdAt) < limit ? newest : null;
  }

  /// [late], o anki adımın süresi ([sendTimeout] veya [answerTimeout]) doldu mu?
  static HelpStage stage(EmergencyAlert? alert, {required bool late}) {
    if (alert == null || !alert.sent) {
      return late ? HelpStage.unreachable : HelpStage.sending;
    }
    if (!alert.isActive) return HelpStage.coming;
    return late ? HelpStage.unanswered : HelpStage.delivered;
  }
}
