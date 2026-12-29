import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/logic/pin_rules.dart';

void main() {
  test('kolay tahmin edilen PIN kabul edilmez', () {
    for (final easy in ['1234', '4321', '0000', '7777', '6789', '9876']) {
      expect(PinRules.problem(easy), isNotNull, reason: easy);
    }
  });

  test('sıradan bir PIN kabul edilir', () {
    for (final ok in ['2580', '1235', '9012', '1122']) {
      expect(PinRules.problem(ok), isNull, reason: ok);
    }
  });

  test('ilk dört yanlışta beklenmez, beşinciden sonra süre uzar', () {
    expect(PinRules.waitAfter(4), Duration.zero);
    expect(PinRules.waitAfter(5), const Duration(minutes: 1));
    expect(PinRules.waitAfter(6), const Duration(minutes: 5));
    expect(PinRules.waitAfter(7), const Duration(minutes: 15));
    expect(PinRules.waitAfter(8), const Duration(hours: 1));
    expect(PinRules.waitAfter(50), const Duration(hours: 1));
  });
}
