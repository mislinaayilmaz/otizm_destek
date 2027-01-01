import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/logic/typing_rules.dart';

void main() {
  String clean(RegExp unwanted, String typed) => typed.replaceAll(unwanted, '');

  test('ada yalnızca harf, boşluk, kesme ve tire yazılır', () {
    expect(clean(TypingRules.notInName, 'Ayşe Nur'), 'Ayşe Nur');
    expect(
      clean(TypingRules.notInName, 'Çağrı-Işıl O\'Neil'),
      'Çağrı-Işıl O\'Neil',
    );
    expect(clean(TypingRules.notInName, 'Ali123 😀!'), 'Ali ');
    expect(clean(TypingRules.notInName, 'Ali❤️1️⃣'), 'Ali');
  });

  test('başlığa rakam ve noktalama yazılır, emoji yazılmaz', () {
    expect(
      clean(TypingRules.notInTitle, 'Diş fırçala (2 dk), sonra uyu!'),
      'Diş fırçala (2 dk), sonra uyu!',
    );
    expect(clean(TypingRules.notInTitle, 'Yüzme🏊 ⭐️'), 'Yüzme ');
  });

  test('e-postaya boşluk ve Türkçe harf yazılmaz', () {
    expect(clean(TypingRules.notInEmail, 'ali @örnek.com 😀'), 'ali@rnek.com');
  });

  group('telefon yazıldıkça 05XX XXX XX XX olur', () {
    const cases = {
      '': '',
      '0': '0',
      '5': '05',
      '0555': '0555',
      '05551': '0555 1',
      '05551234567': '0555 123 45 67',
      '5551234567': '0555 123 45 67',
      '+90 555 123 45 67': '0555 123 45 67',
      'a0555-123-45-67 899': '0555 123 45 67',
      // Cep telefonu 05 ile başlar.
      '0212': '0',
      '7': '',
    };
    for (final MapEntry(key: typed, value: shown) in cases.entries) {
      test(
        '"$typed" → "$shown"',
        () => expect(TypingRules.phone(typed), shown),
      );
    }
  });
}
