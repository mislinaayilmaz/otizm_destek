import 'package:flutter/services.dart';

import 'package:otizm_destek/backend/logic/emoji_input.dart';
import 'package:otizm_destek/backend/logic/typing_rules.dart';

/// Yazı alanlarının `inputFormatters` listeleri: istenmeyen karakter hiç
/// yazılmaz. Kurallar: [TypingRules].
abstract final class Typing {
  static final name = _only(TypingRules.notInName, TypingRules.nameMax);
  static final email = _only(TypingRules.notInEmail, TypingRules.emailMax);
  static final account = _only(TypingRules.notInAccount, TypingRules.emailMax);
  static final phone = <TextInputFormatter>[_PhoneFormatter()];
  static final emoji = <TextInputFormatter>[_OneEmojiFormatter()];
  static final password = <TextInputFormatter>[
    LengthLimitingTextInputFormatter(TypingRules.passwordMax),
  ];

  /// Program adımı, yer adı, ilgi alanı, arama.
  static List<TextInputFormatter> title({int max = TypingRules.titleMax}) =>
      _only(TypingRules.notInTitle, max);

  static List<TextInputFormatter> _only(RegExp unwanted, int max) => [
    FilteringTextInputFormatter.deny(unwanted),
    LengthLimitingTextInputFormatter(max),
  ];
}

/// "05551234567" yazıldıkça "0555 123 45 67" görünür.
class _PhoneFormatter extends TextInputFormatter {
  static final _digit = RegExp('[0-9]');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue now,
  ) {
    final text = TypingRules.phone(now.text);
    // İmleç, sağındaki rakam sayısına göre yerinde kalır; ortadan silerken
    // sona atlamaz.
    final caret = now.selection.end.clamp(0, now.text.length);
    var after = _digit.allMatches(now.text.substring(caret)).length;
    var at = text.length;
    while (after > 0 && at > 0) {
      at--;
      if (_digit.hasMatch(text[at])) after--;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: at),
    );
  }
}

/// Alanda her zaman tek bir emoji kalır; harf ve rakam kabul edilmez.
class _OneEmojiFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue now,
  ) {
    final emoji = EmojiInput.last(now.text);
    if (emoji == null) return old;
    return TextEditingValue(
      text: emoji,
      selection: TextSelection.collapsed(offset: emoji.length),
    );
  }
}
