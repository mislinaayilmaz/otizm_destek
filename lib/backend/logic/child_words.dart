import 'package:otizm_destek/backend/models/emotion.dart';

/// Çocuğun söylediklerini anlamak için ortak kurallar. Bulut'un sohbeti
/// (`CompanionBrain`) ve Sakinleş (`CalmGuide`) aynı sözcükleri tanır.
///
/// Bütün yöntemler [normalize] edilmiş cümle bekler.
abstract final class ChildWords {
  /// Türkçe büyük/küçük harf dönüşümü ve noktalama temizliği.
  static String normalize(String text) => text
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Cümlede bu köklerden biriyle başlayan sözcük var mı? Sözcüğün ortası
  /// sayılmaz: "saçım", "açım" değildir.
  static bool says(String sentence, Iterable<String> stems) =>
      stems.any((stem) => ' $sentence'.contains(' $stem'));

  /// Cümlede bu sözcüklerden biri tek başına geçiyor mu?
  static bool saysExactly(String sentence, Iterable<String> words) =>
      words.any((word) => ' $sentence '.contains(' $word '));

  /// Acı ve tehlike: her şeyden önce yardım önerilir.
  static bool needsHelp(String sentence) => says(sentence, const [
    'acıyor',
    'ağrı',
    'yardım',
    'imdat',
    'düştüm',
    'kanıyor',
    'yaralan',
    'canım yanıyor',
    'kayboldum',
  ]);

  /// Ses, ışık veya kalabalık çok geldi.
  static bool isOverwhelmed(String sentence) => says(sentence, const [
    'gürültü',
    'ses çok',
    'çok ses',
    'kulağım',
    'çok parlak',
    'ışık çok',
    'kalabalık',
    'bunaldım',
  ]);

  static bool isHungry(String sentence) =>
      says(sentence, const ['acıktım', 'açım', 'yemek', 'karnım']);

  static bool isThirsty(String sentence) =>
      says(sentence, const ['susadım', 'su iste', 'su içmek']);

  static bool needsToilet(String sentence) =>
      says(sentence, const ['tuvalet', 'çişim', 'kakam']);

  static bool wantsFamily(String sentence) =>
      says(sentence, const ['anne', 'baba', 'ailem']);

  static bool saysYes(String sentence) =>
      says(sentence, const ['evet', 'olur', 'tamam']);

  static bool saysNo(String sentence) =>
      says(sentence, const ['hayır', 'istemiyorum', 'yok']);

  /// Cümlede adı geçen duygu; olumsuz sözler önce [splitNegated] ile ayrılır.
  static Emotion? feeling(String sentence) {
    for (final MapEntry(key: mood, value: stems) in _feelings.entries) {
      if (says(sentence, stems)) return mood;
    }
    return null;
  }

  static const _feelings = {
    Emotion.sad: [
      'üzgün',
      'üzüldüm',
      'ağlıyorum',
      'ağladım',
      'mutsuz',
      'kötüyüm',
      'kötü hissed',
    ],
    Emotion.scared: ['kork', 'endişe', 'kabus', 'ürktüm'],
    Emotion.angry: ['kızgın', 'kızdım', 'sinir', 'öfke', 'bağırmak'],
    Emotion.tired: ['yorgun', 'yoruldum', 'uykum', 'uyumak', 'uykulu'],
    Emotion.happy: [
      'mutlu',
      'iyiyim',
      'güzel',
      'harika',
      'sevindim',
      'neşeli',
      'eğlen',
    ],
  };

  /// "mutlu değilim", "korkmuyorum" gibi olumsuz sözleri cümleden ayırır:
  /// geri kalan sözler ve olumsuz olanlar.
  ///
  /// Yardımcı sözcükten ("değilim", "istemiyorum", "hissetmiyorum") önceki
  /// sözcük de olumsuzdur; ama o kendi başına bir cümleyse ("üzgünüm
  /// istemiyorum") yerinde kalır.
  static (String, String) splitNegated(String said) {
    final rest = <String>[];
    final negated = <String>[];
    for (final word in said.split(' ')) {
      final helper = _negativeHelper.hasMatch(word);
      if (!helper && !_negativeVerb.hasMatch(word)) {
        rest.add(word);
        continue;
      }
      if (helper && rest.isNotEmpty && !_fullSentence.hasMatch(rest.last)) {
        negated.add(rest.removeLast());
      }
      negated.add(word);
    }
    return (rest.join(' '), negated.join(' '));
  }

  static final _negativeHelper = RegExp('^(değil|istemi|isteme|hissetm)');
  static final _negativeVerb = RegExp('.(m[ıiuü]yor|m[ae]d[ıi])');
  static final _fullSentence = RegExp(r'[ıiuü]m$');
}
