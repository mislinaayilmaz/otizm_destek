part of 'child_words.dart';

class EnglishChildWords extends ChildWords {
  const EnglishChildWords();

  /// "I'm" → "im", "don't" → "dont". "Good morning" gibi selamlar duygu
  /// sayılmasın diye tek sözcük olur.
  @override
  String normalize(String text) =>
      ChildWords._clean(text.toLowerCase().replaceAll(RegExp('[\'’‘]'), ''))
          .replaceAllMapped(_greetingWithGood, (m) => 'good${m[1]}');

  static final _greetingWithGood = RegExp(
    r'\bgood (morning|afternoon|evening|night|bye)\b',
  );

  @override
  final helpStems = const [
    'hurt',
    'pain',
    'ache',
    'aching',
    'headache',
    'stomachache',
    'help',
    'ouch',
    'emergency',
    'i fell',
    'bleed',
    'blood',
    'injured',
    'burning',
    'cant breathe',
    'can not breathe',
    'cannot breathe',
    'im lost',
    'i am lost',
    'got lost',
  ];

  @override
  final overwhelmedStems = const [
    'noise',
    'noisy',
    'loud',
    'my ears',
    'too bright',
    'too much',
    'too many people',
    'crowd',
  ];

  @override
  final hungryStems = const ['hungry', 'food', 'eat ', 'eating', 'snack'];
  @override
  final thirstyStems = const ['thirsty', 'water', 'drink'];
  @override
  final toiletStems = const ['toilet', 'bathroom', 'potty', 'pee ', 'poo '];
  @override
  final familyStems = const [
    'mum',
    'mom',
    'mama',
    'mother',
    'dad',
    'papa',
    'father',
    'parents',
    'family',
  ];
  @override
  final yesStems = const ['yes', 'yeah', 'yep', 'ok ', 'okay', 'sure'];
  @override
  final noStems = const ['no ', 'nope', 'nah '];

  @override
  final feelings = const {
    Emotion.sad: [
      'sad ',
      'unhappy',
      'upset',
      'cry ',
      'crying',
      'cried',
      'feel bad',
      'feeling bad',
    ],
    Emotion.scared: [
      'scared',
      'scary',
      'afraid',
      'frightened',
      'worried',
      'nightmare',
    ],
    Emotion.angry: ['angry', 'mad ', 'annoyed', 'furious', 'scream'],
    Emotion.tired: ['tired', 'sleep', 'exhausted'],
    Emotion.happy: [
      'happy',
      'good ',
      'great',
      'fine ',
      'glad',
      'nice',
      'fun ',
      'excited',
    ],
  };

  @override
  final quiet = const [
    'quiet',
    'silent',
    'silence',
    'hush',
    'shush',
    'shh',
    'stop',
    'enough',
  ];
  @override
  final refusing = const ['dont want', 'not want', 'dont like'];
  @override
  final goodFeelings = const [
    'happy',
    'good ',
    'great',
    'fine ',
    'ok ',
    'okay',
    'well ',
    'calm',
  ];

  @override
  final hug = const ['hug', 'cuddle'];
  @override
  final bored = const ['bored', 'boring'];
  @override
  final play = const ['play', 'game'];
  @override
  final watch = const ['video', 'watch', 'cartoon', 'movie', 'film'];
  @override
  final calmDown = const ['calm', 'breath', 'relax'];
  @override
  final love = const ['i love you', 'love you', 'i like you'];
  @override
  final greeting = const [
    'hello',
    'hi ',
    'hey ',
    'goodmorning',
    'goodafternoon',
    'goodevening',
  ];
  @override
  final thanks = const ['thank'];
  @override
  final goodbye = const ['bye', 'goodbye', 'goodnight', 'see you'];

  /// Olumsuz sözcükten ("not", "don't") yeni bir söze kadar olan kısım
  /// olumsuzdur: "I am not happy but I am calm" → "not happy".
  @override
  (String, String) splitNegated(String said) {
    final rest = <String>[];
    final negated = <String>[];
    var negating = false;
    for (final word in said.split(' ')) {
      if (_negative.contains(word)) {
        negating = true;
      } else if (negating && _newThought.contains(word)) {
        negating = false;
      }
      (negating ? negated : rest).add(word);
    }
    return (rest.join(' '), negated.join(' '));
  }

  static const _negative = {
    'not',
    'dont',
    'doesnt',
    'didnt',
    'isnt',
    'arent',
    'wasnt',
    'cant',
    'cannot',
    'wont',
    'never',
  };
  static const _newThought = {
    'i',
    'im',
    'and',
    'but',
    'because',
    'so',
    'then',
    'please',
  };
}
