import 'package:flutter_test/flutter_test.dart';

import 'package:otizm_destek/backend/logic/screen_time_policy.dart';
import 'package:otizm_destek/backend/models/child_settings.dart';

void main() {
  const settings = ChildSettings(
    dailyLimitMinutes: 60,
    allowedFromHour: 8,
    allowedToHour: 20,
  );

  ScreenTimeStatus evaluate({
    required int hour,
    int used = 0,
    ChildSettings s = settings,
    bool lockedOutside = false,
  }) => ScreenTimePolicy.evaluate(
    settings: s,
    now: DateTime(2026, 11, 3, hour),
    usedMinutesToday: used,
    lockedOutside: lockedOutside,
  );

  test('izinli saatte ve süre dolmadıysa kullanılabilir', () {
    expect(evaluate(hour: 10, used: 30), ScreenTimeStatus.allowed);
  });

  test('günlük süre dolunca mola', () {
    expect(evaluate(hour: 10, used: 60), ScreenTimeStatus.limitReached);
  });

  test('izinli saatlerin dışında mola', () {
    expect(evaluate(hour: 7), ScreenTimeStatus.outsideAllowedHours);
    expect(evaluate(hour: 20), ScreenTimeStatus.outsideAllowedHours);
  });

  test('kayıtlı yerin dışındayken kilitli; süre dolduysa o söylenir', () {
    expect(
      evaluate(hour: 10, lockedOutside: true),
      ScreenTimeStatus.outsidePlaces,
    );
    // "Dönünce açılır" demek, süre bittiyse yanlış olurdu.
    expect(
      evaluate(hour: 10, used: 60, lockedOutside: true),
      ScreenTimeStatus.limitReached,
    );
  });

  test('süre sınırı yoksa yalnızca saat kontrol edilir', () {
    final noLimit = settings.copyWith(clearDailyLimit: true);
    expect(evaluate(hour: 10, used: 500, s: noLimit), ScreenTimeStatus.allowed);
  });
}
