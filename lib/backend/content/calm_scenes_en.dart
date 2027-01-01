import 'package:otizm_destek/backend/models/calm_scene.dart';
import 'package:otizm_destek/backend/models/companion_action.dart';

import 'calm_scenes.dart' show calmMenu, calmQuiet;

const _breathe = CalmChoice(
  '🫧',
  'Let\'s breathe',
  goTo: 'nefes',
  words: ['breath', 'calm', 'relax'],
);
const _story = CalmChoice(
  '📖',
  'Tell a story',
  goTo: 'masallar',
  words: ['story', 'stories', 'tale'],
);
const _play = CalmChoice(
  '🎈',
  'Let\'s play',
  goTo: 'oyna',
  words: ['play', 'game'],
);
const _quiet = CalmChoice('🤫', 'Let\'s be quiet', goTo: calmQuiet);
const _family = CalmChoice(
  '📻',
  'Talk to my family',
  action: CompanionAction.talkToParent,
  words: ['family', 'mum', 'mom', 'dad', 'walkie'],
);
const _help = CalmChoice(
  '🆘',
  'Ask for help',
  action: CompanionAction.askForHelp,
  words: ['help'],
);

/// Sahnelerin İngilizcesi; kimlikler, resimler ve geçişler
/// `calm_scenes_tr.dart` ile aynıdır.
const calmScenesEn = <String, CalmScene>{
  calmMenu: CalmScene(
    'What shall we do now?',
    choices: [_breathe, _story, _play, _quiet],
  ),
  calmQuiet: CalmScene(
    'Okay. I am quietly here with you.',
    resting: true,
    choices: [CalmChoice('💬', 'Let\'s talk', goTo: calmMenu)],
  ),

  // --- Güvenlik, ihtiyaç ve duygular ---
  'yardim': CalmScene(
    'Thank you for telling me. Let\'s tell your family right away.',
    choices: [_help, _family],
  ),
  'aile': CalmScene(
    'You want your family. We can tell them now.',
    choices: [_family, _help],
  ),
  'ihtiyac': CalmScene(
    'It is very good that you told me. Let\'s tell your family.',
    choices: [_family, _help],
  ),
  'gurultu': CalmScene(
    'It may all be too much for you. You can cover your ears. '
    'Shall I be quiet too?',
    choices: [
      CalmChoice('🤫', 'Yes, be quiet', goTo: calmQuiet, words: ['yes']),
      _breathe,
      _family,
    ],
    next: calmQuiet,
  ),
  'uzgun': CalmScene(
    'I heard that you feel sad. It is okay to be sad. I am here with you.',
    choices: [_breathe, _story, _family, _quiet],
    next: 'nefes',
  ),
  'korkmus': CalmScene(
    'I heard that you are scared. I am here with you. '
    'We can breathe slowly together.',
    choices: [_breathe, _story, _family, _quiet],
    next: 'nefes',
  ),
  'kizgin': CalmScene(
    'You feel angry. Being angry is a feeling too. '
    'Squeeze your hands and slowly let go.',
    choices: [_breathe, _story, _family, _quiet],
    next: 'nefes',
  ),
  'yorgun': CalmScene(
    'You are tired. Resting feels good. You can close your eyes.',
    choices: [_story, _quiet],
    next: calmQuiet,
  ),

  // --- Nefes ---
  'nefes': CalmScene(
    'Look at me. Breathe in when I grow, breathe out when I shrink.',
    breathe: true,
    next: 'nefes_sonu',
  ),
  'nefes_sonu': CalmScene(
    'How do you feel now?',
    choices: [
      CalmChoice(
        '😌',
        'Better',
        goTo: calmMenu,
        says: 'I am glad to hear that.',
        words: ['good ', 'fine', 'happy', 'nice', 'great', 'calm'],
      ),
      CalmChoice(
        '😟',
        'Still bad',
        goTo: 'destek',
        says: 'That is okay. It is good that you told me.',
        words: ['bad', 'worse'],
        isNo: true,
      ),
      CalmChoice(
        '🫧',
        'Once more',
        goTo: 'nefes',
        words: ['again', 'one more', 'repeat', 'breath'],
      ),
    ],
    next: calmMenu,
  ),
  'destek': CalmScene(
    'I am here with you. What would you like?',
    choices: [_family, _help, _story, _quiet],
  ),

  // --- Masallar ---
  'masallar': CalmScene(
    'Which story shall I tell?',
    choices: [
      CalmChoice('☁️', 'Little cloud', goTo: 'masal_bulut', words: ['cloud']),
      CalmChoice('🐢', 'Turtle', goTo: 'masal_kaplumbaga', words: ['tortoise']),
      CalmChoice('⭐', 'Star', goTo: 'masal_yildiz'),
    ],
    next: 'masal_bulut',
  ),

  'masal_bulut': CalmScene(
    'A little cloud was moving slowly in the sky. '
    'Below, it saw a forest and a sea. Where should it go?',
    picture: '☁️',
    choices: [
      CalmChoice(
        '🌳',
        'To the forest',
        goTo: 'bulut_orman',
        words: ['forest', 'tree'],
      ),
      CalmChoice(
        '🌊',
        'To the sea',
        goTo: 'bulut_deniz',
        words: ['sea', 'ocean'],
      ),
    ],
    next: 'bulut_orman',
  ),
  'bulut_orman': CalmScene(
    'The cloud came to the forest. The leaves were moving slowly. '
    'There was a little bird on a branch. What should the bird do?',
    picture: '🌳',
    choices: [
      CalmChoice(
        '🎵',
        'Sing a song',
        goTo: 'bulut_son',
        says: 'The bird sang a soft song. The cloud listened.',
        words: ['sing', 'song'],
      ),
      CalmChoice(
        '😴',
        'Sleep',
        goTo: 'bulut_son',
        says: 'The bird closed its eyes and slept. The cloud was very quiet.',
      ),
    ],
    heard: 'That is a nice idea.',
    next: 'bulut_son',
  ),
  'bulut_deniz': CalmScene(
    'The cloud came to the sea. The waves came and went slowly. '
    'There was a fish in the water. What should the fish do?',
    picture: '🌊',
    choices: [
      CalmChoice(
        '🫧',
        'Make bubbles',
        goTo: 'bulut_son',
        says: 'The fish made little bubbles. The bubbles went up slowly.',
        words: ['bubble'],
      ),
      CalmChoice(
        '🐟',
        'Swim',
        goTo: 'bulut_son',
        says: 'The fish swam slowly. The cloud moved along with it.',
      ),
    ],
    heard: 'That is a nice idea.',
    next: 'bulut_son',
  ),
  'bulut_son': CalmScene(
    'Evening came. The stars came out. '
    'The little cloud closed its eyes and rested. The story is over.',
    picture: '🌙',
    next: calmMenu,
  ),

  'masal_kaplumbaga': CalmScene(
    'A little turtle was walking slowly. It was not in a hurry. '
    'It saw a flower on the way. What colour should the flower be?',
    picture: '🐢',
    choices: [
      CalmChoice(
        '💛',
        'Yellow',
        goTo: 'kaplumbaga_yagmur',
        says: 'The flower was yellow and smelled very nice.',
      ),
      CalmChoice(
        '💜',
        'Purple',
        goTo: 'kaplumbaga_yagmur',
        says: 'The flower was purple and smelled very nice.',
      ),
      CalmChoice(
        '🤍',
        'White',
        goTo: 'kaplumbaga_yagmur',
        says: 'The flower was white and smelled very nice.',
      ),
    ],
    heard: 'That is a nice colour.',
    next: 'kaplumbaga_yagmur',
  ),
  'kaplumbaga_yagmur': CalmScene(
    'Then it started to rain. Where should the turtle go?',
    picture: '🌧️',
    choices: [
      CalmChoice(
        '🐢',
        'Into its shell',
        goTo: 'kaplumbaga_son',
        says: 'It was warm and quiet inside the shell. The turtle rested.',
        words: ['shell'],
      ),
      CalmChoice(
        '🍃',
        'Under a leaf',
        goTo: 'kaplumbaga_son',
        says: 'The leaf was big. The turtle did not get wet.',
        words: ['leaf', 'leaves'],
      ),
    ],
    heard: 'That is a nice idea.',
    next: 'kaplumbaga_son',
  ),
  'kaplumbaga_son': CalmScene(
    'The rain stopped. The sun came out. '
    'The turtle walked slowly to its home. The story is over.',
    picture: '🌤️',
    next: calmMenu,
  ),

  'masal_yildiz': CalmScene(
    'There was a little star in the sky. It was sleepy. '
    'First it wanted to say good night. Who should it say it to?',
    picture: '⭐',
    choices: [
      CalmChoice(
        '🌙',
        'To the moon',
        goTo: 'yildiz_sira',
        says: 'The moon said good night to the star too.',
        words: ['moon'],
      ),
      CalmChoice(
        '🦉',
        'To the owl',
        goTo: 'yildiz_sira',
        says: 'The owl said good night to the star too.',
        words: ['owl', 'bird'],
      ),
    ],
    heard: 'They said good night to the star too.',
    next: 'yildiz_sira',
  ),
  'yildiz_sira': CalmScene(
    'Now it is your turn. Can you say good night to the star?',
    picture: '⭐',
    choices: [
      CalmChoice(
        '💬',
        'Good night',
        goTo: 'yildiz_son',
        says: 'The star heard you.',
        words: ['night'],
      ),
      CalmChoice(
        '👋',
        'I waved',
        goTo: 'yildiz_son',
        says: 'The star saw you.',
        words: ['wave', 'waving'],
      ),
    ],
    next: 'yildiz_son',
  ),
  'yildiz_son': CalmScene(
    'The light of the star slowly went down. The star slept. '
    'The sky was quiet. The story is over.',
    picture: '🌌',
    next: calmMenu,
  ),

  // --- Küçük oyunlar ---
  'oyna': CalmScene(
    'What shall we play?',
    choices: [
      CalmChoice(
        '🔎',
        'Find colours',
        goTo: 'renk_mavi',
        words: ['colour', 'color'],
      ),
      CalmChoice('🐾', 'Animals', goTo: 'hayvanlar', words: ['animal']),
      CalmChoice('🔢', 'Count', goTo: 'say', words: ['number']),
    ],
    next: 'renk_mavi',
  ),

  'renk_mavi': CalmScene(
    'Look around slowly. Can you see something blue? '
    'Say its name when you find it.',
    picture: '🔵',
    choices: [
      CalmChoice(
        '👀',
        'Found it',
        goTo: 'renk_yesil',
        says: _found,
        words: _foundWords,
      ),
      CalmChoice(
        '🤷',
        'I can\'t see one',
        goTo: 'renk_yesil',
        says: 'That is okay.',
        isNo: true,
      ),
    ],
    heard: _found,
    next: 'renk_yesil',
  ),
  'renk_yesil': CalmScene(
    'Now let\'s look for something green. Tell me when you see it.',
    picture: '🟢',
    choices: [
      CalmChoice(
        '👀',
        'Found it',
        goTo: 'renk_sari',
        says: _found,
        words: _foundWords,
      ),
      CalmChoice(
        '🤷',
        'I can\'t see one',
        goTo: 'renk_sari',
        says: 'That is okay.',
        isNo: true,
      ),
    ],
    heard: _found,
    next: 'renk_sari',
  ),
  'renk_sari': CalmScene(
    'The last colour is yellow. Is there something yellow?',
    picture: '🟡',
    choices: [
      CalmChoice(
        '👀',
        'Found it',
        goTo: 'renk_son',
        says: _found,
        words: _foundWords,
      ),
      CalmChoice(
        '🤷',
        'I can\'t see one',
        goTo: 'renk_son',
        says: 'That is okay.',
        isNo: true,
      ),
    ],
    heard: _found,
    next: 'renk_son',
  ),
  'renk_son': CalmScene(
    'We looked for three colours. You looked around very carefully.',
    picture: '🌈',
    next: calmMenu,
  ),

  'hayvanlar': CalmScene(
    'Which animal shall we think of?',
    picture: '🐾',
    choices: [
      CalmChoice('🐱', 'Cat', goTo: 'kedi', words: ['kitten', 'kitty']),
      CalmChoice('🐶', 'Dog', goTo: 'kopek', words: ['puppy']),
      CalmChoice('🐦', 'Bird', goTo: 'kus'),
      CalmChoice('🐟', 'Fish', goTo: 'balik'),
    ],
    heard: 'That is a nice animal too.',
    next: calmMenu,
  ),
  'kedi': CalmScene(
    'A cat has soft fur. A cat purrs when it relaxes. '
    'Can you purr slowly too?',
    picture: '🐱',
    choices: [
      CalmChoice(
        '😺',
        'I purred',
        goTo: 'hayvanlar',
        says: 'What a soft sound.',
        words: ['purr'],
      ),
      _otherAnimal,
    ],
    heard: 'I heard you.',
    next: calmMenu,
  ),
  'kopek': CalmScene(
    'A dog wags its tail when it is happy. Can you wave your hand slowly too?',
    picture: '🐶',
    choices: [
      CalmChoice(
        '👋',
        'I waved',
        goTo: 'hayvanlar',
        says: 'You waved very nicely.',
        words: ['wave', 'waving'],
      ),
      _otherAnimal,
    ],
    next: calmMenu,
  ),
  'kus': CalmScene(
    'A bird opens its wings and flies. Can you open your arms slowly too?',
    picture: '🐦',
    choices: [
      CalmChoice(
        '🙆',
        'I opened them',
        goTo: 'hayvanlar',
        says: 'Your arms opened very wide.',
        words: ['open', 'i did'],
      ),
      _otherAnimal,
    ],
    next: calmMenu,
  ),
  'balik': CalmScene(
    'A fish swims quietly in the water. Bubbles come out of its mouth. '
    'Can you blow slowly too?',
    picture: '🐟',
    choices: [
      CalmChoice(
        '🫧',
        'I blew',
        goTo: 'hayvanlar',
        says: 'You blew very slowly and nicely.',
        words: ['blew', 'blow', 'blue'],
      ),
      _otherAnimal,
    ],
    next: calmMenu,
  ),

  'say': CalmScene(
    'Show your fingers. Let\'s count slowly together.',
    picture: '🖐️',
    next: 'say_1',
  ),
  'say_1': CalmScene('One.', picture: '1️⃣', next: 'say_2'),
  'say_2': CalmScene('Two.', picture: '2️⃣', next: 'say_3'),
  'say_3': CalmScene('Three.', picture: '3️⃣', next: 'say_4'),
  'say_4': CalmScene('Four.', picture: '4️⃣', next: 'say_5'),
  'say_5': CalmScene('Five.', picture: '5️⃣', next: 'say_son'),
  'say_son': CalmScene(
    'We counted to five. Shall we count again?',
    picture: '🖐️',
    choices: [
      CalmChoice(
        '🔁',
        'Once more',
        goTo: 'say',
        words: ['again', 'one more', 'repeat', 'yes'],
      ),
      CalmChoice(
        '🎈',
        'Another game',
        goTo: 'oyna',
        words: ['another', 'other', 'game'],
        isNo: true,
      ),
    ],
    next: calmMenu,
  ),
};

const _found = 'Well found.';
const _foundWords = ['found', 'see', 'here', 'there'];

const _otherAnimal = CalmChoice(
  '🐾',
  'Another animal',
  goTo: 'hayvanlar',
  words: ['another', 'other'],
  isNo: true,
);
