import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/content/communication_cards.dart';
import 'package:otizm_destek/backend/models/activity_type.dart';
import 'package:otizm_destek/backend/services/speech_service.dart';

import 'package:otizm_destek/frontend/screens/child/widgets/child_widgets.dart';
import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';

/// Konuşma kartları: dokunulan kart sesli okunur ve cümle şeridine eklenir.
class CommunicationBoardScreen extends ConsumerStatefulWidget {
  const CommunicationBoardScreen({super.key});

  @override
  ConsumerState<CommunicationBoardScreen> createState() =>
      _CommunicationBoardScreenState();
}

class _CommunicationBoardScreenState
    extends ConsumerState<CommunicationBoardScreen> {
  static const _maxSentenceLength = 5;

  final List<CommunicationCard> _sentence = [];

  SpeechService get _speech => ref.read(speechServiceProvider);

  void _addCard(CommunicationCard card) {
    _speech.speak(card.text);
    if (_sentence.length >= _maxSentenceLength) return;
    setState(() => _sentence.add(card));
  }

  void _speakSentence() =>
      _speech.speak(_sentence.map((c) => c.text).join(' '));

  @override
  Widget build(BuildContext context) {
    return ChildPage.activity(
      ActivityType.communication,
      body: Column(
        children: [
          _SentenceStrip(
            cards: _sentence,
            onSpeak: _sentence.isEmpty ? null : _speakSentence,
            onClear: _sentence.isEmpty ? null : () => setState(_sentence.clear),
          ),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                ChildUi.dockClearance,
              ),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: [
                for (final card in communicationCards(context.strings))
                  BigCardButton(
                    emoji: card.emoji,
                    label: card.text,
                    emojiSize: 40,
                    color: AppColors.mint,
                    onTap: () => _addCard(card),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SentenceStrip extends StatelessWidget {
  const _SentenceStrip({
    required this.cards,
    required this.onSpeak,
    required this.onClear,
  });

  final List<CommunicationCard> cards;
  final VoidCallback? onSpeak;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(12),
      height: 96,
      decoration: BoxDecoration(
        color: AppColors.childSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: cards.isEmpty
                ? Text(
                    context.strings.cardsTouch,
                    style: TextStyle(
                      fontSize: 20,
                      color: AppColors.childTextSoft,
                    ),
                  )
                : ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final c in cards)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            c.emoji,
                            style: const TextStyle(fontSize: 44),
                          ),
                        ),
                    ],
                  ),
          ),
          IconButton(
            iconSize: 40,
            tooltip: context.strings.cardsSay,
            onPressed: onSpeak,
            icon: const Icon(Icons.volume_up_rounded),
          ),
          IconButton(
            iconSize: 40,
            tooltip: context.strings.cardsClear,
            onPressed: onClear,
            icon: const Icon(Icons.backspace_outlined),
          ),
        ],
      ),
    );
  }
}
