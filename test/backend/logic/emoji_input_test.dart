import 'package:flutter_test/flutter_test.dart';
import 'package:otizm_destek/backend/logic/emoji_input.dart';

void main() {
  test('yazılanlardan yalnızca son emojiyi alır', () {
    expect(EmojiInput.last('🦷'), '🦷');
    expect(EmojiInput.last('🦷🛁'), '🛁');
    expect(EmojiInput.last('diş 🪥'), '🪥');
  });

  test('birleşik emojiler bölünmez', () {
    expect(EmojiInput.last('👨‍👩‍👧'), '👨‍👩‍👧');
    expect(EmojiInput.last('👍🏽'), '👍🏽');
    expect(EmojiInput.last('🇹🇷'), '🇹🇷');
    expect(EmojiInput.last('❤️'), '❤️');
    expect(EmojiInput.last('1️⃣'), '1️⃣');
  });

  test('emoji yoksa null', () {
    expect(EmojiInput.last(''), isNull);
    expect(EmojiInput.last('abc 12 #'), isNull);
  });
}
