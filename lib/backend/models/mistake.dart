import 'package:otizm_destek/backend/utils/read_map.dart';

/// Oyunda yanlış seçilen bir cevap; ebeveyn raporunda görünür.
class Mistake {
  const Mistake({
    required this.question,
    required this.picked,
    required this.expected,
  });

  /// Çocuğa sorulan ("Kırmızı olanı bul").
  final String question;

  /// Çocuğun seçtiği ve doğrusu.
  final String picked;
  final String expected;

  Map<String, dynamic> toMap() => {
    'question': question,
    'picked': picked,
    'expected': expected,
  };

  static Mistake? tryFromMap(Map<String, dynamic> map) {
    final question = map.read<String>('question');
    final picked = map.read<String>('picked');
    if (question == null || picked == null) return null;
    return Mistake(
      question: question,
      picked: picked,
      expected: map.read<String>('expected') ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Mistake &&
      other.question == question &&
      other.picked == picked &&
      other.expected == expected;

  @override
  int get hashCode => Object.hash(question, picked, expected);
}
