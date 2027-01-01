import 'package:otizm_destek/l10n/app_strings.dart';

/// İletişim panosundaki bir kart (AAC / PECS yaklaşımı).
class CommunicationCard {
  const CommunicationCard(this.emoji, this.text);

  final String emoji;

  /// Karta dokununca sesli okunan ifade.
  final String text;
}

/// Varsayılan kart seti.
///
/// TODO(içerik): Ebeveynin kendi fotoğraflarıyla kart eklemesi (Firebase Storage).
List<CommunicationCard> communicationCards(AppStrings strings) => [
  CommunicationCard('🙋', strings.cardMe),
  CommunicationCard('🙏', strings.cardWant),
  CommunicationCard('🚫', strings.cardDontWant),
  CommunicationCard('💧', strings.cardWater),
  CommunicationCard('🍽️', strings.cardFood),
  CommunicationCard('🚽', strings.cardToilet),
  CommunicationCard('🧸', strings.cardPlay),
  CommunicationCard('😴', strings.stepSleep),
  CommunicationCard('🆘', strings.help),
  CommunicationCard('✋', strings.cardBreak),
  CommunicationCard('👍', strings.cardYes),
  CommunicationCard('👎', strings.cardNo),
  CommunicationCard('👩', strings.cardMum),
  CommunicationCard('👨', strings.cardDad),
  CommunicationCard('🤕', strings.cardHurts),
  CommunicationCard('🏠', strings.cardGoHome),
];
