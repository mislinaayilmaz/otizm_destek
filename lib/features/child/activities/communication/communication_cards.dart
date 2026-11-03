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
const defaultCommunicationCards = [
  CommunicationCard('🙋', 'Ben'),
  CommunicationCard('🙏', 'İstiyorum'),
  CommunicationCard('🚫', 'İstemiyorum'),
  CommunicationCard('💧', 'Su'),
  CommunicationCard('🍽️', 'Yemek'),
  CommunicationCard('🚽', 'Tuvalet'),
  CommunicationCard('🧸', 'Oyun'),
  CommunicationCard('😴', 'Uyku'),
  CommunicationCard('🆘', 'Yardım'),
  CommunicationCard('✋', 'Mola'),
  CommunicationCard('👍', 'Evet'),
  CommunicationCard('👎', 'Hayır'),
  CommunicationCard('👩', 'Anne'),
  CommunicationCard('👨', 'Baba'),
  CommunicationCard('🤕', 'Acıyor'),
  CommunicationCard('🏠', 'Eve gitmek'),
];
