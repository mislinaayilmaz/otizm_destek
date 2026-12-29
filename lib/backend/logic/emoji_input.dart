import 'package:characters/characters.dart';

/// Klavyeden yazılanlardan tek bir emoji ayıklar.
abstract final class EmojiInput {
  static final _emoji = RegExp(
    // Dart destekler; denetleyici bu Unicode özelliğini tanımıyor.
    // ignore: valid_regexps
    r'\p{Extended_Pictographic}|[\u{1F1E6}-\u{1F1FF}\u20E3]',
    unicode: true,
  );

  /// [text] içindeki son emoji; hiç yoksa `null`. Aile, ten rengi ve bayrak
  /// gibi birleşik emojiler bölünmez.
  static String? last(String text) {
    for (final character in text.characters.toList().reversed) {
      if (_emoji.hasMatch(character)) return character;
    }
    return null;
  }
}
