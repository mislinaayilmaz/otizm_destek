part of 'child_words.dart';

class TurkishChildWords extends ChildWords {
  const TurkishChildWords();

  @override
  String normalize(String text) => ChildWords._clean(
    text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase(),
  );

  @override
  final helpStems = const [
    'acıyor',
    'ağrı',
    'yardım',
    'imdat',
    'düştüm',
    'kanıyor',
    'yaralan',
    'canım yanıyor',
    'kayboldum',
  ];

  @override
  final overwhelmedStems = const [
    'gürültü',
    'ses çok',
    'çok ses',
    'kulağım',
    'çok parlak',
    'ışık çok',
    'kalabalık',
    'bunaldım',
  ];

  @override
  final hungryStems = const ['acıktım', 'açım', 'yemek', 'karnım'];
  @override
  final thirstyStems = const ['susadım', 'su iste', 'su içmek'];
  @override
  final toiletStems = const ['tuvalet', 'çişim', 'kakam'];
  @override
  final familyStems = const ['anne', 'baba', 'ailem'];
  @override
  final yesStems = const ['evet', 'olur', 'tamam'];
  @override
  final noStems = const ['hayır', 'istemiyorum', 'yok'];

  @override
  final feelings = const {
    Emotion.sad: [
      'üzgün',
      'üzüldüm',
      'ağlıyorum',
      'ağladım',
      'mutsuz',
      'kötüyüm',
      'kötü hissed',
    ],
    Emotion.scared: ['kork', 'endişe', 'kabus', 'ürktüm'],
    Emotion.angry: ['kızgın', 'kızdım', 'sinir', 'öfke', 'bağırmak'],
    Emotion.tired: ['yorgun', 'yoruldum', 'uykum', 'uyumak', 'uykulu'],
    Emotion.happy: [
      'mutlu',
      'iyiyim',
      'güzel',
      'harika',
      'sevindim',
      'neşeli',
      'eğlen',
    ],
  };

  @override
  final quiet = const [
    'sus',
    'susar',
    'sessiz',
    'sessizlik',
    'konuşma',
    'dur',
    'yeter',
  ];
  @override
  final refusing = const ['istem'];
  @override
  final goodFeelings = const ['mutlu', 'iyi', 'güzel', 'sakin'];

  @override
  final hug = const ['sarıl'];
  @override
  final bored = const ['sıkıldım', 'sıkılıyorum', 'canım sıkıl'];
  @override
  final play = const ['oyna', 'oyun'];
  @override
  final watch = const ['video', 'izle', 'çizgi film', 'film'];
  @override
  final calmDown = const ['sakin', 'nefes', 'rahatla'];
  @override
  final love = const ['seni seviyorum', 'seni sevdim'];
  @override
  final greeting = const ['merhaba', 'selam', 'günaydın', 'iyi akşamlar'];
  @override
  final thanks = const ['teşekkür', 'sağ ol', 'sağol'];
  @override
  final goodbye = const ['hoşça kal', 'görüşürüz', 'bay bay', 'güle güle'];

  /// Yardımcı sözcükten ("değilim", "istemiyorum", "hissetmiyorum") önceki
  /// sözcük de olumsuzdur; ama o kendi başına bir cümleyse ("üzgünüm
  /// istemiyorum") yerinde kalır.
  @override
  (String, String) splitNegated(String said) {
    final rest = <String>[];
    final negated = <String>[];
    for (final word in said.split(' ')) {
      final helper = _negativeHelper.hasMatch(word);
      if (!helper && !_negativeVerb.hasMatch(word)) {
        rest.add(word);
        continue;
      }
      if (helper && rest.isNotEmpty && !_fullSentence.hasMatch(rest.last)) {
        negated.add(rest.removeLast());
      }
      negated.add(word);
    }
    return (rest.join(' '), negated.join(' '));
  }

  static final _negativeHelper = RegExp('^(değil|istemi|isteme|hissetm)');
  static final _negativeVerb = RegExp('.(m[ıiuü]yor|m[ae]d[ıi])');
  static final _fullSentence = RegExp(r'[ıiuü]m$');
}
