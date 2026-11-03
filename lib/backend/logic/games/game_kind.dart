/// Oyunlar bölümündeki oyunlar.
///
/// Her oyun tek bir beceriye odaklanır; kurallar basit, turlar kısa (5 tur),
/// yanlış cevapta ceza yoktur.
enum GameKind {
  match('Aynısını Bul', '🧩', 'Aynı resmi bul', 'Görsel dikkat'),
  colors('Renkler', '🎨', 'Rengi eşleştir', 'Renk tanıma'),
  emotions('Duygular', '😊', 'Duyguyu bul', 'Duygu tanıma'),
  counting('Sayalım', '🔢', 'Kaç tane olduğunu say', 'Sayma'),
  sequence('Sırala', '👣', 'Adımları sırayla diz', 'Sıralama ve rutin'),
  memory('Hafıza', '🃏', 'Eş kartları bul', 'Görsel hafıza');

  const GameKind(this.title, this.emoji, this.instruction, this.skill);

  final String title;
  final String emoji;

  /// Oyuna girerken sesli okunan kısa yönerge.
  final String instruction;

  /// Ebeveyn raporlarında ve oyun kartında görünen beceri.
  final String skill;

  static GameKind? tryParse(String? name) {
    for (final kind in values) {
      if (kind.name == name) return kind;
    }
    return null;
  }
}

/// Bir oyunda kaç tur oynanacağı.
const roundsPerGame = 5;
