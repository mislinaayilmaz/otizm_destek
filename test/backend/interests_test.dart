import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/content/interests.dart';
import 'package:otizm_destek/backend/logic/emoji_input.dart';

void main() {
  List<String> find(String query) => [
    for (final interest in Interests.search(query)) interest.tr,
  ];

  test('geniş, tekrarsız ve eski seçenekleri de içeren liste', () {
    final names = [for (final interest in Interests.all) interest.tr];
    expect(names.length, greaterThanOrEqualTo(150));
    expect(names.toSet(), hasLength(names.length));
    expect(
      names,
      containsAll([
        'Hayvanlar', 'Trenler', 'Arabalar', 'Müzik', //
        'Renkler', 'Sayılar', 'Uzay', 'Doğa',
      ]),
      reason: 'kayıtlı profiller bu adları taşıyor',
    );
    for (final interest in Interests.all) {
      expect(EmojiInput.last(interest.emoji), interest.emoji);
      expect(interest.tr.length, lessThanOrEqualTo(Interests.maxLength));
    }
  });

  test('arama büyük harfe ve Türkçe harflere takılmaz', () {
    expect(find('KÖPEK'), contains('Köpekler'));
    expect(find('kopek'), contains('Köpekler'));
    expect(find('İnşaat'), contains('İnşaat makineleri'));
    expect(find('insaat'), contains('İnşaat makineleri'));
    expect(find('trains'), contains('Trenler'));
    expect(find('zzz'), isEmpty);
  });

  test('aranan sözcükle başlayanlar önce gelir', () {
    expect(find('ba').first, startsWith('Ba'));
  });

  test('boş arama hiçbir şeyi elemez', () {
    expect(Interests.search('  '), hasLength(Interests.all.length));
  });

  test('kayıtlı ad listedeyse resmiyle, değilse yazıldığı gibi gösterilir', () {
    expect(Interests.byName('Trenler')?.emoji, '🚂');
    expect(Interests.byName('Asansörcülük'), isNull);
  });

  test('oyun resimleri: tek ilgi alanı bir, genel başlık bütün grup', () {
    expect(Interests.pictures(['Trenler', 'Kendi yazdığı']), ['🚂']);
    final animals = Interests.pictures(['Hayvanlar']);
    expect(animals.length, greaterThan(10));
    expect(animals, contains(Interests.byName('Köpekler')!.emoji));
    expect(Interests.pictures(const []), isEmpty);
  });
}
