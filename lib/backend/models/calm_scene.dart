import 'companion_action.dart';

/// Bulut'un Sakinleş'teki sohbetinden bir parça: söylediği söz ve çocuğun
/// verebileceği cevaplar. İçerik `content/calm_scenes.dart` dosyasındadır.
class CalmScene {
  const CalmScene(
    this.text, {
    this.picture,
    this.choices = const [],
    this.next,
    this.heard,
    this.breathe = false,
    this.resting = false,
  });

  /// Sesli okunan ve ekranda yazan söz.
  final String text;

  /// Bulut'un yanında görünen resim (emoji).
  final String? picture;

  /// Boşsa cevap beklenmez, Bulut kendiliğinden [next] ile sürdürür.
  final List<CalmChoice> choices;

  /// Çocuk susarsa veya başka bir şey söylerse geçilecek sahne.
  /// `null`: burada beklenir.
  final String? next;

  /// Seçeneklerde olmayan bir cevaba söylenen söz ("Ne güzel buldun.").
  final String? heard;

  /// Söz bitince birlikte nefes alınır.
  final bool breathe;

  /// Bulut susar ve dinlemez, yalnızca yavaşça nefes alır.
  final bool resting;
}

/// Çocuğun söyleyerek veya resmine dokunarak verebileceği cevap.
class CalmChoice {
  const CalmChoice(
    this.emoji,
    this.label, {
    this.goTo,
    this.action,
    this.says,
    this.words = const [],
    this.isNo = false,
  });

  final String emoji;
  final String label;

  /// Açılacak sahne. Bunun yerine [action] verilirse başka ekrana gidilir.
  final String? goTo;
  final CompanionAction? action;

  /// Bulut'un bu cevaba karşılığı; yeni sahnenin sözünden önce söylenir.
  final String? says;

  /// Konuşurken bu cevap sayılan sözcük başlangıçları.
  final List<String> words;

  /// "Hayır", "yapamıyorum" gibi olumsuz sözler de bu cevap sayılır.
  final bool isNo;
}
