import 'package:flutter_test/flutter_test.dart';

import 'package:otizm_destek/backend/models/schedule_item.dart';

ScheduleItem _step(String title, int order, [String? time]) => ScheduleItem(
  id: title,
  title: title,
  emoji: '🧸',
  order: order,
  timeLabel: time,
);

List<String> _titles(List<ScheduleItem> items) => [
  for (final item in ScheduleItem.inDayOrder(items)) item.title,
];

void main() {
  test('sonradan eklenen adım saatine göre araya girer', () {
    expect(
      _titles([
        _step('Uyan', 0, '07:30'),
        _step('Uyku', 1, '20:30'),
        _step('Park', 2, '10:00'),
      ]),
      ['Uyan', 'Park', 'Uyku'],
    );
  });

  test('saati olmayan adımlar eklendiği sırayla sonda kalır', () {
    expect(
      _titles([
        _step('Resim', 0),
        _step('Kahvaltı', 1, '08:00'),
        _step('Kitap', 2),
      ]),
      ['Kahvaltı', 'Resim', 'Kitap'],
    );
  });

  test('aynı saatte önce eklenen önce gelir', () {
    expect(
      _titles([_step('İkinci', 5, '09:00'), _step('Birinci', 1, '09:00')]),
      ['Birinci', 'İkinci'],
    );
  });

  test('elle yazılmış eski saatler de doğru sıralanır', () {
    expect(
      _titles([
        _step('Öğlen', 0, '12:00'),
        _step('Sabah', 1, '8:30'),
        _step('Belirsiz', 2, 'öğleden sonra'),
      ]),
      ['Sabah', 'Öğlen', 'Belirsiz'],
    );
  });
}
