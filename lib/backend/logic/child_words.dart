import 'package:otizm_destek/backend/models/emotion.dart';

part 'child_words_en.dart';
part 'child_words_tr.dart';

/// Çocuğun söylediklerini anlamak için ortak kurallar. Bulut'un sohbeti
/// (`CompanionBrain`) ve Sakinleş (`CalmGuide`) aynı sözcükleri tanır.
///
/// Her dilin sözcükleri kendi dosyasındadır. Listelerdekiler sözcük
/// başlangıcıdır ("yorul" → "yoruldum"); sonunda boşluk olan tam sözcüktür.
/// Bütün yöntemler [normalize] edilmiş cümle bekler.
abstract class ChildWords {
  const ChildWords();

  factory ChildWords.of(String language) =>
      language == 'tr' ? const TurkishChildWords() : const EnglishChildWords();

  /// Küçük harfe çevirir, noktalamayı temizler.
  String normalize(String text);

  /// Olumsuz sözleri ("mutlu değilim", "not happy") cümleden ayırır:
  /// geri kalan sözler ve olumsuz olanlar.
  (String, String) splitNegated(String said);

  // --- Sözcük listeleri ---
  List<String> get helpStems;
  List<String> get overwhelmedStems;
  List<String> get hungryStems;
  List<String> get thirstyStems;
  List<String> get toiletStems;
  List<String> get familyStems;
  List<String> get yesStems;
  List<String> get noStems;
  Map<Emotion, List<String>> get feelings;

  /// Bulut'un susması istenince tek başına söylenen sözcükler.
  List<String> get quiet;

  /// Olumsuz sözün içinde: istemediğini mi, iyi olmadığını mı söylüyor?
  List<String> get refusing;
  List<String> get goodFeelings;

  List<String> get hug;
  List<String> get bored;
  List<String> get play;
  List<String> get watch;
  List<String> get calmDown;
  List<String> get love;
  List<String> get greeting;
  List<String> get thanks;
  List<String> get goodbye;

  /// Cümlede bu köklerden biriyle başlayan sözcük var mı? Sözcüğün ortası
  /// sayılmaz: "saçım", "açım" değildir.
  bool says(String sentence, Iterable<String> stems) =>
      stems.any((stem) => ' $sentence '.contains(' $stem'));

  /// Cümlede bu sözcüklerden biri tek başına geçiyor mu?
  bool saysExactly(String sentence, Iterable<String> words) =>
      words.any((word) => ' $sentence '.contains(' $word '));

  /// Acı ve tehlike: her şeyden önce yardım önerilir.
  bool needsHelp(String sentence) => says(sentence, helpStems);

  /// Ses, ışık veya kalabalık çok geldi.
  bool isOverwhelmed(String sentence) => says(sentence, overwhelmedStems);

  bool isHungry(String sentence) => says(sentence, hungryStems);
  bool isThirsty(String sentence) => says(sentence, thirstyStems);
  bool needsToilet(String sentence) => says(sentence, toiletStems);
  bool wantsFamily(String sentence) => says(sentence, familyStems);
  bool saysYes(String sentence) => says(sentence, yesStems);
  bool saysNo(String sentence) => says(sentence, noStems);

  /// Cümlede adı geçen duygu; olumsuz sözler önce [splitNegated] ile ayrılır.
  Emotion? feeling(String sentence) {
    for (final MapEntry(key: mood, value: stems) in feelings.entries) {
      if (says(sentence, stems)) return mood;
    }
    return null;
  }

  static String _clean(String text) => text
      .replaceAll(RegExp(r'[^\p{L}\p{N}\s]', unicode: true), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
