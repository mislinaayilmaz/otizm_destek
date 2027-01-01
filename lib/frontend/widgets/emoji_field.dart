import 'package:flutter/material.dart';

import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

import 'typing.dart';

/// Resim seçimi: klavyeden herhangi bir emoji ya da hazır [suggestions].
class EmojiField extends StatelessWidget {
  const EmojiField({
    super.key,
    required this.controller,
    required this.suggestions,
    required this.hint,
    this.onChanged,
  });

  final TextEditingController controller;
  final List<String> suggestions;
  final String hint;
  final VoidCallback? onChanged;

  void _suggest(String emoji) {
    controller.text = emoji;
    onChanged?.call();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          SizedBox(
            width: 88,
            child: TextField(
              controller: controller,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28),
              inputFormatters: Typing.emoji,
              decoration: InputDecoration(labelText: context.strings.emoji),
              // Dokununca eski emoji seçilir; yazılan onun yerine geçer.
              onTap: () => controller.selection = TextSelection(
                baseOffset: 0,
                extentOffset: controller.text.length,
              ),
              onChanged: (_) => onChanged?.call(),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(hint, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      ValueListenableBuilder(
        valueListenable: controller,
        builder: (_, value, _) => Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final emoji in suggestions)
              ChoiceChip(
                label: Text(emoji, style: const TextStyle(fontSize: 22)),
                selected: value.text == emoji,
                onSelected: (_) => _suggest(emoji),
              ),
          ],
        ),
      ),
    ],
  );
}
