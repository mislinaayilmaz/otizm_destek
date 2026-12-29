import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/logic/help_call_policy.dart';
import 'package:otizm_destek/backend/models/emergency_alert.dart';

void main() {
  final now = DateTime(2026, 12, 29, 15);

  EmergencyAlert call({
    String id = 'a',
    AlertStatus status = AlertStatus.active,
    Duration age = Duration.zero,
    bool sent = true,
  }) => EmergencyAlert(
    id: id,
    childId: 'c',
    status: status,
    createdAt: now.subtract(age),
    sent: sent,
  );

  group('süren çağrı', () {
    test('açık çağrı yoksa yok', () {
      expect(HelpCallPolicy.ongoing([], now), isNull);
    });

    test('cevap bekleyen çağrı 5 dakika boyunca aynı çağrıdır', () {
      final fresh = call(age: const Duration(minutes: 4, seconds: 59));
      expect(HelpCallPolicy.ongoing([fresh], now), fresh);
      final old = call(age: const Duration(minutes: 5));
      expect(HelpCallPolicy.ongoing([old], now), isNull);
    });

    test('"geliyorum" denmiş çağrı 30 dakika boyunca aynı çağrıdır', () {
      final fresh = call(
        status: AlertStatus.acknowledged,
        age: const Duration(minutes: 29),
      );
      expect(HelpCallPolicy.ongoing([fresh], now), fresh);
      final old = call(
        status: AlertStatus.acknowledged,
        age: const Duration(minutes: 30),
      );
      expect(HelpCallPolicy.ongoing([old], now), isNull);
    });

    test('yalnızca en yeni çağrıya bakılır', () {
      final newest = call(id: 'yeni', age: const Duration(minutes: 1));
      final older = call(
        id: 'eski',
        status: AlertStatus.acknowledged,
        age: const Duration(minutes: 7),
      );
      expect(HelpCallPolicy.ongoing([newest, older], now), newest);
    });
  });

  group('çocuğa gösterilen durum', () {
    test('gönderilene kadar "haber veriyorum", uzarsa "ulaşamadım"', () {
      expect(HelpCallPolicy.stage(null, late: false), HelpStage.sending);
      expect(HelpCallPolicy.stage(null, late: true), HelpStage.unreachable);
      final queued = call(sent: false);
      expect(HelpCallPolicy.stage(queued, late: false), HelpStage.sending);
      expect(HelpCallPolicy.stage(queued, late: true), HelpStage.unreachable);
    });

    test('gidince "haber verdim", cevap gecikirse "henüz görmedi"', () {
      expect(HelpCallPolicy.stage(call(), late: false), HelpStage.delivered);
      expect(HelpCallPolicy.stage(call(), late: true), HelpStage.unanswered);
    });

    test('ebeveyn cevap verince gecikme önemsizdir', () {
      final seen = call(status: AlertStatus.acknowledged);
      expect(HelpCallPolicy.stage(seen, late: false), HelpStage.coming);
      expect(HelpCallPolicy.stage(seen, late: true), HelpStage.coming);
    });
  });
}
