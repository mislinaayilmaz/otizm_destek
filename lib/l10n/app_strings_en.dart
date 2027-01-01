// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_strings.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppStringsEn extends AppStrings {
  AppStringsEn([String locale = 'en']) : super(locale);

  @override
  String get cancel => 'Cancel';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get saveFailed => 'Could not save. Check your internet connection.';

  @override
  String get loadFailed => 'Could not load. Check your internet connection.';

  @override
  String get whoWillUse => 'Who is using the app?';

  @override
  String get child => 'Child';

  @override
  String get childCardDetail => 'Games, cards and Help';

  @override
  String get parent => 'Parent';

  @override
  String get parentCardSignIn => 'Log in or create an account';

  @override
  String get parentCardUnlock => 'Opens with Face ID or PIN';

  @override
  String get parentCardPin => 'Opens with PIN';

  @override
  String get whichChild => 'Which child is using it?';

  @override
  String get childNeedsParent =>
      'A parent needs to log in first. Choose Parent and log in.';

  @override
  String get noChildYet =>
      'No child has been added yet. Choose Parent and add your child.';

  @override
  String get onePhoneHint =>
      'If you share one phone, you don\'t need a code: go back and log in as Parent.';

  @override
  String get usePassword => 'Use password';

  @override
  String get accountField => 'Email or phone';

  @override
  String get accountInvalid => 'Enter your email address or mobile number.';

  @override
  String get signIn => 'Log in';

  @override
  String get signUpPrompt => 'Don\'t have an account? Sign up';

  @override
  String get signInAgain =>
      'For your security, please log in again. You will then set a PIN for this phone.';

  @override
  String get passwordMissing => 'Enter your password.';

  @override
  String get sendCode => 'Send code';

  @override
  String get smsInsteadOfPassword =>
      'You don\'t need a password to log in by phone; we will text you a 6-digit code.';

  @override
  String codeSentTo(String destination) {
    return 'If it is registered, we sent a 6-digit code to $destination. The code is valid for 10 minutes.';
  }

  @override
  String get codeMissing => 'Enter the 6-digit code we sent you.';

  @override
  String get resend => 'Send again';

  @override
  String resendIn(String time) {
    return 'Send again ($time)';
  }

  @override
  String get changeAccount => 'Use a different email or phone';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get forgotPasswordIntro =>
      'We will send a link to your email or a 6-digit code to your phone.';

  @override
  String get send => 'Send';

  @override
  String resetLinkSent(String destination) {
    return 'If it is registered, we sent an email to $destination.';
  }

  @override
  String get resetLinkSteps =>
      'Tap the link in the email and type your new password on the page that opens. Then come back here and log in with it.\n\nIf you can\'t find the email, check your spam folder.';

  @override
  String get backToSignIn => 'Back to login';

  @override
  String get newPassword => 'New password';

  @override
  String get newPasswordAgain => 'New password (again)';

  @override
  String get passwordRule =>
      'At least 8 characters, with a letter and a number';

  @override
  String get passwordsDiffer => 'The passwords do not match.';

  @override
  String get changePassword => 'Change password';

  @override
  String get passwordChanged => 'Your password was changed';

  @override
  String get passwordChangedDetail =>
      'You can now log in with your new password.';

  @override
  String get neverShareCode =>
      'Never share this code with anyone; we will never ask you for it.';

  @override
  String get useAnotherAccount => 'Use another account';

  @override
  String get useAnotherAccountTitle => 'Use another account?';

  @override
  String get useAnotherAccountMessage =>
      'You will be logged out and the login screen will open.';

  @override
  String get signOut => 'Log out';

  @override
  String get save => 'Save';

  @override
  String get sectionsTitle => 'Which sections can your child use?';

  @override
  String get sectionOpen => 'On';

  @override
  String get sectionClosed => 'Off · hidden on your child\'s screen';

  @override
  String get walkieClosed => 'Off · opens only when you call or from Help';

  @override
  String get savedAllOpen => 'Saved. All sections are on.';

  @override
  String savedClosed(String sections) {
    return 'Saved. Off: $sections';
  }

  @override
  String get nothingChanged => 'Save turns on when you change something.';

  @override
  String get pickTime => 'Pick a time';

  @override
  String get done => 'Done';

  @override
  String get clearTime => 'Remove time';

  @override
  String get timeOptional => 'Time (optional)';

  @override
  String get emoji => 'Emoji';

  @override
  String get emojiHint => 'Type an emoji on your keyboard or pick one below.';

  @override
  String get reportGames => 'Game by game';

  @override
  String get reportNoGames => 'No games recorded this week.';

  @override
  String get reportTimeline => 'What and when?';

  @override
  String alertTapHint(String time) {
    return '$time · Tap to open';
  }

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String reportPlays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return 'Played $_temp0';
  }

  @override
  String reportCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return 'finished $_temp0';
  }

  @override
  String reportAnswers(int correct, int wrong) {
    return '$correct correct, $wrong wrong';
  }

  @override
  String reportPairs(int pairs, int tries) {
    return '$pairs pairs in $tries tries';
  }

  @override
  String get reportFinished => 'played to the end';

  @override
  String get reportLeft => 'left before the end';

  @override
  String reportStarted(String time) {
    return 'Started: $time';
  }

  @override
  String reportEnded(String time) {
    return 'Left: $time';
  }

  @override
  String get reportMistakes => 'Questions answered wrong';

  @override
  String reportMistake(String question, String picked, String expected) {
    return '$question → picked $picked (correct: $expected)';
  }

  @override
  String get reportNoMistakes => 'No mistakes';

  @override
  String get reportOldRecord => 'Older record: the game\'s name was not saved';

  @override
  String reportTimesMistaken(String mistake, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return '$mistake · $_temp0';
  }

  @override
  String get breakOutside =>
      'You are out right now.\nGames will open again when you are back.';

  @override
  String get routeTitle => 'Directions';

  @override
  String get routeDrive => 'By car';

  @override
  String get routeWalk => 'On foot';

  @override
  String routeSummary(String distance, String arrival) {
    return '$distance · arrive around $arrival';
  }

  @override
  String get routeNoAccess =>
      'Directions need your location. In iPhone Settings choose Autism Support → Location → \"While Using the App\".';

  @override
  String get routeFailed =>
      'Could not get directions. Check your connection and try again.';

  @override
  String routeNear(String name) {
    return '$name appears to be close to you.';
  }

  @override
  String routeNoChild(String name) {
    return 'No location from $name yet.';
  }

  @override
  String get routeVoice => 'Voice directions in Apple Maps';

  @override
  String routeChildSeen(String name, String ago) {
    return '$name · location $ago';
  }

  @override
  String get tryAgain => 'Try again';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get mapEnlarge => 'Enlarge map';

  @override
  String atPlace(String place) {
    return 'In the $place area';
  }

  @override
  String get outsidePlaces => 'Outside the saved places';

  @override
  String get outsideLocked =>
      'Outside the saved place · games, videos and chat are locked';

  @override
  String get placesTitle => 'Saved places';

  @override
  String get placesEmpty =>
      'Save places such as home or school to be told when your child leaves, or to lock games while they are away.';

  @override
  String get placesNeedLocation =>
      'Alerts and the lock are not working because no location is coming from the child\'s phone.';

  @override
  String get placeAdd => 'Add place';

  @override
  String get placeEdit => 'Edit place';

  @override
  String get placeDelete => 'Delete place';

  @override
  String placeDeleteAsk(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String get placeDeleteDetail => 'Its alerts and lock will also be removed.';

  @override
  String get delete => 'Delete';

  @override
  String get placeName => 'Place name';

  @override
  String get placeNameHint => 'Home, school, grandma…';

  @override
  String get placeSearch => 'Search an address or place';

  @override
  String get placeNotFound => 'No place matches this name or address.';

  @override
  String get placeTapMap => 'Tap the map to move the place.';

  @override
  String get placeChildHere => 'Child\'s location';

  @override
  String get placeMeHere => 'My location';

  @override
  String placeRadius(int radius) {
    return 'Area: $radius m';
  }

  @override
  String get placeRadiusHint =>
      'Phone location can be off by 30–50 metres in the city; a small area may cause false alerts.';

  @override
  String get placeNotifyExit => 'Tell me when they leave';

  @override
  String get placeNotifyEnter => 'Tell me when they arrive';

  @override
  String get placeLock => 'Lock the app while outside';

  @override
  String get placeLockDetail =>
      'Games, videos and chat with Cloudy close and reopen when they return. Help, Walkie, Cards, My Day and Calm always stay open.';

  @override
  String placeSaved(String name) {
    return '$name saved';
  }

  @override
  String placeInfoRadius(int radius) {
    return '$radius m';
  }

  @override
  String get placeInfoExit => 'alert on leaving';

  @override
  String get placeInfoEnter => 'alert on arrival';

  @override
  String get placeInfoLock => 'locked while outside';

  @override
  String get movesTitle => 'Recent movements';

  @override
  String get movesEmpty => 'No movements yet.';

  @override
  String get moveNotice => 'Tell me when they move';

  @override
  String get moveNoticeDetail =>
      'If they move more than 100 metres outside the saved places, at most every 10 minutes. Not while the app is on screen.';

  @override
  String eventLeft(String place) {
    return 'Left the $place area';
  }

  @override
  String eventEntered(String place) {
    return 'Entered the $place area';
  }

  @override
  String eventMoved(String distance) {
    return 'Moved $distance';
  }

  @override
  String eventTitle(String name, String event) {
    return '$name: $event';
  }

  @override
  String eventMovedTitle(String name) {
    return '$name is on the move';
  }

  @override
  String get eventBody => 'You can see where they are in the Location tab.';

  @override
  String get eventBodyLocked =>
      'Games, videos and chat are closed until they return.';

  @override
  String get seeLocation => 'See location';

  @override
  String get awayTitle => 'While you were away';

  @override
  String awayMore(int count) {
    return 'and $count more';
  }

  @override
  String get ok => 'OK';

  @override
  String get calmSpeaking => 'Cloudy is talking';

  @override
  String get calmListening => 'I am listening';

  @override
  String calmHeard(String words) {
    return 'You: $words';
  }

  @override
  String get calmTouchPicture => 'You can tap a picture';

  @override
  String get calmTapToTalk => 'Tap to talk';

  @override
  String get calmReplay => 'Listen again';

  @override
  String get calmHintQuiet => 'Tap to make Cloudy quiet';

  @override
  String get calmHintWake => 'Tap to make Cloudy talk';

  @override
  String get calmBreatheIn => 'Breathe in through your nose';

  @override
  String get calmBreatheOut => 'Breathe out slowly through your mouth';

  @override
  String get calmBreatheStill => 'Breathe in and out slowly';

  @override
  String get childAdd => 'Add child';

  @override
  String get childEdit => 'Child profile';

  @override
  String get childEditAction => 'Edit profile';

  @override
  String get childrenTitle => 'Children';

  @override
  String get childName => 'Name';

  @override
  String childAge(int age) {
    return 'Age: $age';
  }

  @override
  String childYears(int age) {
    return '$age years old';
  }

  @override
  String get childPicture => 'Profile picture';

  @override
  String get childSaveAndPair => 'Save and get a pairing code';

  @override
  String get childSaved => 'Profile saved';

  @override
  String get interests => 'Interests';

  @override
  String get interestsHint =>
      'These pictures appear more often in the matching game.';

  @override
  String get interestsPick => 'Choose interests';

  @override
  String get interestsSearch => 'Search or type your own';

  @override
  String interestsAddOwn(String name) {
    return 'Add \"$name\"';
  }

  @override
  String get interestsNotFound => 'Not in the list. You can add your own.';

  @override
  String interestsFull(int count) {
    return 'You can choose up to $count interests.';
  }

  @override
  String interestsDone(int count) {
    return 'Done ($count)';
  }

  @override
  String get clearSearch => 'Clear search';

  @override
  String get leaveTitle => 'Leave without saving?';

  @override
  String get leaveMessage => 'Your changes will be lost.';

  @override
  String get leaveConfirm => 'Leave';

  @override
  String get leaveStay => 'Keep editing';

  @override
  String get mobilePhone => 'Mobile phone';

  @override
  String get copyAddress => 'Copy address';

  @override
  String get sectionCompanion => 'Let\'s Talk';

  @override
  String get sectionGames => 'Games';

  @override
  String get sectionVideos => 'Videos';

  @override
  String get sectionSchedule => 'My Day';

  @override
  String get sectionCards => 'Cards';

  @override
  String get sectionCalm => 'Calm';

  @override
  String get moodHappy => 'Happy';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodSad => 'Sad';

  @override
  String get moodAngry => 'Angry';

  @override
  String get moodScared => 'Scared';

  @override
  String get moodTired => 'Tired';

  @override
  String get actionGames => 'Let\'s play a game';

  @override
  String get actionVideos => 'Let\'s watch a video';

  @override
  String get actionTalkToFamily => 'Talk to my family now';

  @override
  String get actionHelp => 'Ask for help';

  @override
  String get gameMatch => 'Find the Same';

  @override
  String get gameMatchHint => 'Find the same picture';

  @override
  String get gameMatchSkill => 'Visual attention';

  @override
  String get gameMatchAsk => 'Find the same one';

  @override
  String get gameColors => 'Colours';

  @override
  String get gameColorsHint => 'Match the colour';

  @override
  String get gameColorsSkill => 'Knowing colours';

  @override
  String gameColorsAsk(Object color) {
    return 'Find the $color one';
  }

  @override
  String get gameEmotions => 'Feelings';

  @override
  String get gameEmotionsHint => 'Find the feeling';

  @override
  String get gameEmotionsSkill => 'Knowing feelings';

  @override
  String gameEmotionsAsk(Object mood) {
    return 'Find the $mood face';
  }

  @override
  String get gameCounting => 'Let\'s Count';

  @override
  String get gameCountingHint => 'Count how many';

  @override
  String get gameCountingSkill => 'Counting';

  @override
  String get gameSequence => 'In Order';

  @override
  String get gameSequenceHint => 'Put the steps in order';

  @override
  String get gameSequenceSkill => 'Order and routines';

  @override
  String gameSequenceStep(Object title, Object step) {
    return '$title: step $step';
  }

  @override
  String get gameMemory => 'Memory';

  @override
  String get gameMemoryHint => 'Find the matching cards';

  @override
  String get gameMemorySkill => 'Visual memory';

  @override
  String get colorRed => 'Red';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorPurple => 'Purple';

  @override
  String get countApples => 'How many apples are there?';

  @override
  String get countStars => 'How many stars are there?';

  @override
  String get countFish => 'How many fish are there?';

  @override
  String get countBalloons => 'How many balloons are there?';

  @override
  String get countFlowers => 'How many flowers are there?';

  @override
  String get countCars => 'How many cars are there?';

  @override
  String get routineHands => 'Let\'s wash our hands';

  @override
  String get stepWet => 'Wet';

  @override
  String get stepSoap => 'Soap';

  @override
  String get stepRub => 'Rub';

  @override
  String get stepRinse => 'Rinse';

  @override
  String get stepDry => 'Dry';

  @override
  String get routineTeeth => 'Let\'s brush our teeth';

  @override
  String get stepTakeBrush => 'Take the brush';

  @override
  String get stepPaste => 'Add toothpaste';

  @override
  String get stepBrush => 'Brush';

  @override
  String get stepRinseMouth => 'Rinse your mouth';

  @override
  String get routineDress => 'Let\'s get dressed';

  @override
  String get stepShirt => 'T-shirt';

  @override
  String get stepTrousers => 'Trousers';

  @override
  String get stepSocks => 'Socks';

  @override
  String get stepShoes => 'Shoes';

  @override
  String get routineSleep => 'Bedtime';

  @override
  String get stepBath => 'Bath';

  @override
  String get stepPyjamas => 'Pyjamas';

  @override
  String get stepStory => 'Story';

  @override
  String get stepSleep => 'Sleep';

  @override
  String get cardMe => 'Me';

  @override
  String get cardWant => 'I want';

  @override
  String get cardDontWant => 'I don\'t want';

  @override
  String get cardWater => 'Water';

  @override
  String get cardFood => 'Food';

  @override
  String get cardToilet => 'Toilet';

  @override
  String get cardPlay => 'Play';

  @override
  String get cardBreak => 'Break';

  @override
  String get cardYes => 'Yes';

  @override
  String get cardNo => 'No';

  @override
  String get cardMum => 'Mum';

  @override
  String get cardDad => 'Dad';

  @override
  String get cardHurts => 'It hurts';

  @override
  String get cardGoHome => 'Go home';

  @override
  String get videoHands => 'Let\'s Wash Our Hands';

  @override
  String get videoTeeth => 'Let\'s Brush Our Teeth';

  @override
  String get videoFeelings => 'Let\'s Learn About Feelings';

  @override
  String get videoBreathing => 'Let\'s Breathe Together';

  @override
  String get videoHello => 'Saying Hello';

  @override
  String get skillSelfCare => 'Self-care';

  @override
  String get skillCalming => 'Calming down';

  @override
  String get skillSocial => 'Social skills';

  @override
  String get timeJustNow => 'just now';

  @override
  String timeMinutesAgo(Object minutes) {
    return '$minutes min ago';
  }

  @override
  String timeHoursAgo(Object hours) {
    return '$hours h ago';
  }

  @override
  String timeDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 ago';
  }

  @override
  String timeHours(Object hours) {
    return '$hours h';
  }

  @override
  String timeHoursMinutes(Object hours, Object minutes) {
    return '$hours h $minutes min';
  }

  @override
  String timeSeconds(Object seconds) {
    return '$seconds s';
  }

  @override
  String timeMinutesSeconds(Object minutes, Object seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get monthNames => 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec';

  @override
  String get weekdayNames => 'Mon Tue Wed Thu Fri Sat Sun';

  @override
  String dayAndMonth(Object day, Object month) {
    return '$day $month';
  }

  @override
  String locationUpdated(Object ago, Object time) {
    return 'Updated: $ago ($time)';
  }

  @override
  String get helpNoLocation => 'No location yet.';

  @override
  String helpLocationAt(Object ago) {
    return 'Location: $ago';
  }

  @override
  String get helpTellChild =>
      'Let your child know you saw it; the screen will say \"Your family is coming\".';

  @override
  String get holdToTalk => 'Hold and talk';

  @override
  String get youAreTalking => 'You are talking… let go to finish';

  @override
  String get walkieOpeningNow => 'Opening the walkie…';

  @override
  String get connectionNone => 'Could not connect';

  @override
  String get walkieNoMic =>
      'No microphone access · you can only listen (Settings → Autism Support → Microphone)';

  @override
  String get pinSet => 'Set your PIN';

  @override
  String get parentAreaReason =>
      'Confirm your identity to open the parent area';

  @override
  String get language => 'Language';

  @override
  String get languageHint =>
      'The app, Cloudy and the videos use this language. It applies to this phone.';

  @override
  String get sayImSad => 'I am sad';

  @override
  String get sayImHappy => 'I am happy';

  @override
  String get sayImScared => 'I am scared';

  @override
  String get sayImAngry => 'I am angry';

  @override
  String get sayImTired => 'I am tired';

  @override
  String get sayTooLoud => 'It is too loud';

  @override
  String get sayWantToPlay => 'I want to play';

  @override
  String get sayWantHug => 'I want a hug';

  @override
  String get breathStart => 'Let\'s breathe together. Sit comfortably.';

  @override
  String get breathIn1 => 'Breathe in slowly through your nose.';

  @override
  String get breathOut1 => 'Now breathe out slowly through your mouth.';

  @override
  String get breathIn2 => 'Slowly in through your nose again.';

  @override
  String get breathOut2 => 'And slowly out.';

  @override
  String get breathIn3 => 'One more time, slowly in.';

  @override
  String get breathOut3 => 'And let it out.';

  @override
  String get breathEnd => 'You did very well. Now you are a little calmer.';

  @override
  String get breakTimeUp =>
      'Screen time is over for today.\nSee you again tomorrow!';

  @override
  String get breakRest => 'It is time to rest now.';

  @override
  String get breakTitle => 'Break time';

  @override
  String get familyComingSpoken =>
      'Your family is coming! They saw your message and are on their way to you.';

  @override
  String get bannerComingTalk => 'Your family is coming · Tap to talk';

  @override
  String get bannerWalkieTalk => 'Your family is on the walkie · Tap to talk';

  @override
  String get familyComing => 'Your family is coming';

  @override
  String get hello => 'Hello';

  @override
  String childStars(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: '$stars stars',
      one: '1 star',
    );
    return '⭐ You have $_temp0';
  }

  @override
  String get moodQuestion => 'How do you feel today?';

  @override
  String get moodShared => 'Your family can see how you feel.';

  @override
  String get walkieChildWaiting => 'You can talk when your family joins';

  @override
  String get walkieChildPeer => 'Your family is talking, listen';

  @override
  String get walkieChildHeard => 'They can hear you';

  @override
  String get walkieOpening => 'Opening the walkie';

  @override
  String get connecting => 'Connecting';

  @override
  String get walkieChildUnavailable => 'You cannot talk right now';

  @override
  String get walkieChildNoMic =>
      'The microphone is off. Ask your family for help.';

  @override
  String get walkieFamilyHears => 'Your family can hear you';

  @override
  String get walkieReleaseHint => 'Let go of the button when you finish.';

  @override
  String get walkieFamilyTalks => 'Your family is talking';

  @override
  String get walkieListenHint => 'Listen quietly.';

  @override
  String get walkieFamilyHere => 'Your family is here!';

  @override
  String get walkieHoldHint => 'Hold the button, talk, then let go.';

  @override
  String get walkieFamilySoon => 'Your family will join soon';

  @override
  String get walkieFamilySoonHint =>
      'You can talk here when your family opens the walkie.';

  @override
  String get walkieNotWorking => 'The walkie is not working right now';

  @override
  String get askFamily => 'You can ask your family for help.';

  @override
  String get waitABit => 'Wait a little.';

  @override
  String get sectionClosedTitle => 'This section is closed right now';

  @override
  String get sectionClosedHint =>
      'You can choose something else on the home page.';

  @override
  String get homePage => 'Home page';

  @override
  String get cardsTouch => 'Tap the cards';

  @override
  String get cardsSay => 'Say it';

  @override
  String get cardsClear => 'Clear';

  @override
  String get companionAskAgain =>
      'How do you feel now? You can tell me or choose a picture.';

  @override
  String get companionListening => 'I am listening…';

  @override
  String get companionPictures => 'You can talk by choosing a picture.';

  @override
  String get companionStopListening => 'Stop listening';

  @override
  String get companionTapToStop => 'Tap when you finish';

  @override
  String get gameTryAgain => 'Let\'s try again';

  @override
  String get gameGreat => 'Great!';

  @override
  String get gameGreatStar => 'Great! 🌟';

  @override
  String gameRound(Object total, Object current) {
    return 'Round $current of $total';
  }

  @override
  String get gameDoneTitle => 'You played very well!';

  @override
  String gameStarsWon(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: 'stars',
      one: 'star',
    );
    return '⭐ × $stars $_temp0 for you';
  }

  @override
  String get gameTriedWell => 'You tried very well.';

  @override
  String get gamePlayAgain => 'Play again';

  @override
  String get gameOther => 'Another game';

  @override
  String get memorySpoken => 'Tap the cards and find the pairs.';

  @override
  String get memoryFoundStar => 'You found a pair! 🌟';

  @override
  String get memoryAll => 'Great! You found them all.';

  @override
  String get memoryFound => 'You found a pair!';

  @override
  String get memoryTitle => 'Find the pairs';

  @override
  String get memoryHidden => 'Hidden card';

  @override
  String sequenceSpoken(Object title) {
    return '$title. What do we do first?';
  }

  @override
  String sequenceDone(Object step) {
    return '$step. Great! You did it in the right order.';
  }

  @override
  String get helpSending => 'I am telling your family…';

  @override
  String get helpUnsent => 'I could not reach your family yet.';

  @override
  String get helpUnsentAdult =>
      'If an adult is near you, ask them for help. Your message is ready and will go by itself soon.';

  @override
  String get helpUnsentCall =>
      'You can call your family. Your message is ready and will go by itself soon.';

  @override
  String get helpSent => 'I told your family.';

  @override
  String get helpSentHint =>
      'Stay calm, you are safe. They will be with you soon. You can breathe slowly while you wait.';

  @override
  String get helpUnseen => 'Your family has not seen the message yet.';

  @override
  String get helpUnseenAdult =>
      'Your message is waiting for them. If an adult is near you, ask them for help.';

  @override
  String get helpUnseenCall =>
      'Your message is waiting for them. You can call your family if you want.';

  @override
  String get helpComing => 'Your family is coming! 💛';

  @override
  String get helpComingHint =>
      'They saw your message and are on their way to you.';

  @override
  String get back => 'Back';

  @override
  String helpCannotCall(Object phone) {
    return 'This device cannot make calls. Show this number to an adult:\n$phone';
  }

  @override
  String get talkToFamily => 'Talk to my family';

  @override
  String get homeScreen => 'Home screen';

  @override
  String get callFamily => 'Call my family';

  @override
  String get breatheTogether => 'Let\'s breathe together';

  @override
  String get helpByMistake => 'I pressed it by mistake';

  @override
  String get locationDenied => 'Location access is off';

  @override
  String get locationSetupDenied =>
      'To see where your child is, open iPhone Settings → Autism Support → Location, choose \"While Using the App\" and turn on \"Precise Location\".';

  @override
  String get locationServicesOff => 'Location Services are off';

  @override
  String get locationSetupServices =>
      'Location is turned off on this phone. Open Settings → Privacy & Security → Location Services.';

  @override
  String get forParent => 'For the parent';

  @override
  String get locationSetupAsk =>
      'Only you can see where your child is. When the iPhone asks, choose \"Allow While Using App\" and keep \"Precise\" on.';

  @override
  String get locationAllow => 'Allow access';

  @override
  String get locationSharing => 'Location sharing';

  @override
  String get notNow => 'Not now';

  @override
  String get exitPinHint =>
      'This PIN is asked when leaving child mode. Do not tell it to your child.';

  @override
  String get exitPinTitle => 'Set an exit PIN';

  @override
  String get videoMissing => 'Video not found';

  @override
  String get videoAgain => 'Watch again';

  @override
  String get videoPause => 'Pause';

  @override
  String get videoPlay => 'Play';

  @override
  String get videoRestart => 'Start over';

  @override
  String scheduleStepSpoken(Object step) {
    return 'Well done! $step is finished.';
  }

  @override
  String get scheduleAllDone => 'You finished all your steps for today.';

  @override
  String get scheduleNow => 'Now';

  @override
  String get scheduleDone => 'Done';

  @override
  String get scheduleNext => 'Next';

  @override
  String get hintCompanion => 'Chat with Cloudy';

  @override
  String get hintGames => 'Learning games';

  @override
  String get hintVideos => 'Watch and learn';

  @override
  String get hintSchedule => 'Today\'s steps';

  @override
  String get hintCards => 'Show what you want';

  @override
  String get hintWalkie => 'Talk to your family';

  @override
  String get hintCalm => 'Breathe slowly';

  @override
  String get help => 'Help';

  @override
  String get switchToParent => 'Switch to parent mode';

  @override
  String get pairingWrongCode =>
      'The code is wrong or has expired. Get a new code on the parent\'s phone.';

  @override
  String get connectionFailed =>
      'Could not connect. Check the internet and try again.';

  @override
  String get pairingRejected =>
      'The connection was not approved. You can try again with a new code.';

  @override
  String get pairingTitle => 'Pair this device';

  @override
  String pairingIntro(Object length) {
    return 'On the home page of the parent\'s phone, tap \"Pair device\" and enter the $length-digit code here.';
  }

  @override
  String get pairingButton => 'Pair';

  @override
  String pairingDemoCode(Object code) {
    return 'Demo code: $code';
  }

  @override
  String get pairingWaiting => 'Waiting for approval';

  @override
  String get pairingCompare =>
      'The same number will appear on the parent\'s phone. If it matches, approve it there.';

  @override
  String get nameMissing => 'Please enter your name.';

  @override
  String get registerTitle => 'Sign up';

  @override
  String get fullName => 'Full name';

  @override
  String get email => 'Email';

  @override
  String get registerConsent =>
      'I have read the privacy notice and I agree to the processing of my child\'s data and location.';

  @override
  String get createAccount => 'Create account';

  @override
  String get confirmAccount => 'Confirm your parent account';

  @override
  String get accountPassword => 'Account password';

  @override
  String get confirm => 'Confirm';

  @override
  String get bulut => 'Cloudy';

  @override
  String codeInputLabel(Object length) {
    return 'Verification code, $length digits';
  }

  @override
  String get talkButtonLabel => 'Push-to-talk button';

  @override
  String get parentPin => 'Parent PIN';

  @override
  String pinWait(Object time) {
    return 'Too many wrong attempts. Try again at $time';
  }

  @override
  String get pinWrong => 'Wrong PIN, try again.';

  @override
  String get pinForgot => 'I forgot my PIN';

  @override
  String get pinsDiffer => 'The two PINs do not match. Start again.';

  @override
  String get pinRepeat => 'Enter your PIN once more';

  @override
  String get micNeeded =>
      'Microphone access is needed (Settings → Autism Support).';

  @override
  String get holdToTalkHint => 'Hold the button to talk.';

  @override
  String recording(Object time) {
    return 'Listening… $time';
  }

  @override
  String get sending => 'Sending…';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get today => 'Today';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get firstChildTitle => 'Add your first child profile';

  @override
  String get firstChildHint =>
      'With a profile you can pair your child\'s device or switch this phone to child mode.';

  @override
  String get add => 'Add';

  @override
  String childSummary(Object age, int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: 'stars',
      one: 'star',
    );
    return '$age years old · ⭐ $stars $_temp0';
  }

  @override
  String get rightNow => 'RIGHT NOW';

  @override
  String get switchToChild => 'Switch to child mode';

  @override
  String get switchToChildHint =>
      'Hand the phone to your child. Face ID or the PIN is needed to come back.';

  @override
  String get location => 'Location';

  @override
  String get locationTileHint => 'Last seen place';

  @override
  String get walkie => 'Walkie';

  @override
  String get walkieTileHint => 'Talk live';

  @override
  String get dailySchedule => 'Daily schedule';

  @override
  String get scheduleTileHint => 'Picture steps';

  @override
  String get restrictions => 'Limits';

  @override
  String get restrictionsTileHint => 'Time and content';

  @override
  String get reports => 'Reports';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get pairDevice => 'Pair device';

  @override
  String get connectPhone => 'Connect a phone';

  @override
  String phonesConnected(int phones) {
    String _temp0 = intl.Intl.pluralLogic(
      phones,
      locale: localeName,
      other: '$phones phones connected',
      one: '1 phone connected',
    );
    return '$_temp0';
  }

  @override
  String get noMoodYet => 'No feeling chosen yet';

  @override
  String lastMood(Object mood) {
    return 'Last feeling: $mood';
  }

  @override
  String get noMoodHint =>
      'It appears here when your child chooses a feeling in \"Let\'s Talk\".';

  @override
  String correctOf(Object correct, Object total) {
    return '$correct/$total correct';
  }

  @override
  String get seeFullReport => 'See the full report';

  @override
  String get locationUpdates =>
      'The location is updated every few minutes while child mode is open.';

  @override
  String get addChildFirst => 'Add a child first.';

  @override
  String get sharingUnknown => 'Unknown';

  @override
  String get sharingUnknownHint =>
      'The access status appears here when the app is opened on your child\'s device.';

  @override
  String get sharingThisPhone => 'This phone';

  @override
  String get sharingThisPhoneHint =>
      'Child mode runs on your own phone, so the place shown is the location of this phone.';

  @override
  String get sharingApproximate => 'Approximate location';

  @override
  String get sharingApproximateHint =>
      'The location can be off by kilometres. On your child\'s device open Settings → Autism Support → Location and turn on \"Precise Location\".';

  @override
  String get sharingPrecise => 'On · Precise';

  @override
  String get sharingPreciseHint =>
      'It arrives while child mode is open, even with the screen locked. It stops if your child swipes the app closed.';

  @override
  String get sharingNotAsked => 'Access not given yet';

  @override
  String get sharingNotAskedHint =>
      'Open the app on your child\'s device and tap \"Allow access\" on the \"Location sharing\" screen.';

  @override
  String get sharingDeniedHint =>
      'On your child\'s device open Settings → Autism Support → Location and choose \"While Using the App\".';

  @override
  String get sharingServicesHint =>
      'On your child\'s device open Settings → Privacy & Security → Location Services.';

  @override
  String get unlockReason => 'Confirm your identity to open the parent area';

  @override
  String get unlockFaceId => 'Open with Face ID';

  @override
  String get unlockPin => 'Use PIN';

  @override
  String get unlockTryFaceId => 'Try Face ID';

  @override
  String get parentArea => 'Parent area';

  @override
  String get unlockHint => 'Confirm your identity to continue';

  @override
  String unlockHintFor(Object email) {
    return '$email · Confirm your identity to continue';
  }

  @override
  String get tabHome => 'Home';

  @override
  String get settings => 'Settings';

  @override
  String walkieParentWaiting(Object name) {
    return 'You can talk when $name opens the walkie';
  }

  @override
  String walkiePeerTalkingNow(Object name) {
    return '$name is talking…';
  }

  @override
  String get walkieParentTalking => 'You are talking… let go to finish';

  @override
  String get walkieParentNoMic =>
      'No microphone access · you can only listen (Settings → Autism Support → Microphone)';

  @override
  String get walkieDemo =>
      'Demo mode: live voice needs two phones and a Firebase connection.';

  @override
  String get walkieHearsYou => 'Can hear you';

  @override
  String walkieHearsYouHint(Object name) {
    return 'Your voice is playing on $name\'s phone right now.';
  }

  @override
  String walkiePeerTalks(Object name) {
    return '$name is talking';
  }

  @override
  String get walkiePeerTalksHint => 'Listen; you can talk when they finish.';

  @override
  String get connectingNow => 'Connecting…';

  @override
  String get walkieConnectingHint => 'Setting up the voice connection.';

  @override
  String walkieNotYet(Object name) {
    return '$name is not on the walkie yet';
  }

  @override
  String walkieNotYetHint(Object name) {
    return '$name\'s screen now says \"Your family is on the walkie\". When they open it, you can both talk right away.';
  }

  @override
  String get walkieChannelOpen => 'Channel open';

  @override
  String walkieChannelHint(Object name) {
    return 'Hold the button and talk; $name hears you right away. When you let go, $name can answer.';
  }

  @override
  String get walkieFailed => 'No voice connection';

  @override
  String get walkieFailedHint =>
      'Check that both phones are online. The walkie keeps trying.';

  @override
  String get statusConnected => 'Connected';

  @override
  String get statusWaiting => 'Waiting';

  @override
  String get statusFailed => 'Not connected';

  @override
  String reportsOf(Object name) {
    return '$name · Reports';
  }

  @override
  String get reportsEmpty => 'No records in the last 7 days';

  @override
  String get reportsEmptyHint =>
      'Times, game results and feelings appear here as your child uses the app.';

  @override
  String get reportTotal => 'Total';

  @override
  String get reportDailyAverage => 'Daily avg.';

  @override
  String get reportGameCorrect => 'Correct in games';

  @override
  String get reportDailyUse => 'Daily use';

  @override
  String get reportBySection => 'By section';

  @override
  String get reportNoSections => 'No sections used this week.';

  @override
  String get reportMoods => 'Feelings diary';

  @override
  String get reportNoMoods =>
      'No feelings chosen this week. They appear here when your child answers \"How do you feel today?\" on the home screen.';

  @override
  String reportSessions(int sessions, Object time) {
    String _temp0 = intl.Intl.pluralLogic(
      sessions,
      locale: localeName,
      other: '$sessions sessions',
      one: '1 session',
    );
    return '$_temp0 · $time';
  }

  @override
  String reportRate(Object percent) {
    return '$percent% correct';
  }

  @override
  String get screenTime => 'Screen time';

  @override
  String get dailyLimit => 'Daily time limit';

  @override
  String get dailyLimitHint => 'Games, Videos and Let\'s Talk count';

  @override
  String dailyLimitValue(Object minutes) {
    return '$minutes minutes a day';
  }

  @override
  String minutesShort(Object minutes) {
    return '$minutes min';
  }

  @override
  String allowedHours(Object from, Object to) {
    return 'Allowed hours: $from:00 – $to:00';
  }

  @override
  String get difficulty => 'Game difficulty';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get sensorySettings => 'Sensory settings';

  @override
  String get sounds => 'Sounds';

  @override
  String get soundsHint =>
      'Cloudy, instructions and videos. Cards still speak when this is off, because they are your child\'s own words.';

  @override
  String get animations => 'Animations';

  @override
  String get animationsHint => 'When off, the screens stay completely still';

  @override
  String get scheduleReset => 'New day: reset all steps';

  @override
  String get scheduleAddStep => 'Add step';

  @override
  String get scheduleEmpty => 'There are no steps in the schedule.';

  @override
  String get stepCompleted => 'Completed';

  @override
  String get stepWaiting => 'Waiting';

  @override
  String get stepName => 'Step (e.g. Wash your hands)';

  @override
  String get faceIdEnableReason => 'Turn on unlocking with Face ID';

  @override
  String get faceIdFailed =>
      'Face ID could not confirm you. Check Face ID in the device settings.';

  @override
  String get updateMyDetails => 'Update my details';

  @override
  String get updateMyDetailsHint => 'Name, email, phone and password';

  @override
  String get security => 'Security';

  @override
  String get faceIdLock => 'Lock with Face ID';

  @override
  String get faceIdLockHint => 'Face ID is asked when opening the parent area';

  @override
  String get changePin => 'Change the parent PIN';

  @override
  String get changePinHint => 'Asked when Face ID is not available';

  @override
  String get thisDevice => 'This device';

  @override
  String switchToChildFor(Object name) {
    return 'Switch to child mode for $name';
  }

  @override
  String get faceIdToReturn => 'Face ID is needed to come back';

  @override
  String get makeChildsPhone => 'Make this my child\'s phone';

  @override
  String get makeChildsPhoneHint => 'Paired with a code from another phone';

  @override
  String get makeChildsPhoneAsk => 'Make this your child\'s phone?';

  @override
  String get makeChildsPhoneDetail =>
      'The parent area will close and a pairing code will be asked. You can get the code on another phone where your parent account is open.';

  @override
  String get change => 'Change';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyDetail =>
      'Chats with Cloudy are not recorded; only the chosen feeling appears in the reports. Location and voice messages are stored so that only you and the paired device can reach them.';

  @override
  String get signOutAsk => 'Are you sure you want to log out?';

  @override
  String get signOutDetail =>
      'To come back you will need your email and password, then Face ID.';

  @override
  String get newPin => 'New PIN';

  @override
  String get currentPin => 'Your current PIN';

  @override
  String get emailLinkSent =>
      'We sent a confirmation link to the new address; your email changes when you confirm it.';

  @override
  String get emailUpdated => 'Your email was updated.';

  @override
  String get changeEmail => 'Change email';

  @override
  String get newEmail => 'New email';

  @override
  String get currentPassword => 'Current password';

  @override
  String get phoneAdded => 'Your phone number was confirmed and added.';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get enterSmsCode => 'Enter the SMS code';

  @override
  String smsCodeSentTo(Object phone) {
    return 'Enter the 6-digit code sent to $phone.';
  }

  @override
  String get verify => 'Verify';

  @override
  String get newPasswordsDiffer => 'The new passwords do not match.';

  @override
  String get passwordChangedShort => 'Your password was changed.';

  @override
  String get nameUpdated => 'Your name was updated.';

  @override
  String get signInDetails => 'Login details';

  @override
  String get phone => 'Phone';

  @override
  String get phoneNotAdded => 'Not added · add it for password recovery';

  @override
  String phoneVerified(Object phone) {
    return '$phone · verified';
  }

  @override
  String get profileSecurityNote =>
      'For your security, your current password is asked when you change your email or password. A phone number is added only after it is confirmed with an SMS code.';

  @override
  String get notPaired => 'Not connected';

  @override
  String get activeNow => 'Active now';

  @override
  String get noActivity => 'Not in an activity';

  @override
  String get newPhoneTitle => 'A new phone wants to connect';

  @override
  String newPhoneAsk(Object name) {
    return 'A phone entered the code of $name\'s profile. Is this number shown on that phone?';
  }

  @override
  String get newPhoneWarning => 'If you did not enter the code, reject it.';

  @override
  String get newPhoneReject => 'Different, reject';

  @override
  String get newPhoneApprove => 'Same, approve';

  @override
  String asksForHelp(Object name) {
    return '$name is asking for help';
  }

  @override
  String get helpOnMyWay => 'I saw it, I\'m coming';

  @override
  String get talkByWalkie => 'Talk by walkie';

  @override
  String onYourWay(Object name) {
    return 'You are on your way to $name';
  }

  @override
  String get closeCallHint => 'Close the call when you reach them';

  @override
  String get close => 'Close';

  @override
  String get helpPhoneAdd => 'Add a help number';

  @override
  String get helpPhoneAddHint =>
      'So your child can call you if Help is pressed without internet.';

  @override
  String helpPhoneOf(Object name) {
    return 'Help number · $name';
  }

  @override
  String get helpPhoneMissing =>
      'Not added. Your child cannot call you without internet.';

  @override
  String get helpPhone => 'Help number';

  @override
  String helpPhoneDetail(Object name) {
    return 'If $name presses Help without internet, a \"Call my family\" button appears and calls this number.';
  }

  @override
  String get notifyAskTitle => 'Don\'t miss a call for help';

  @override
  String get notifyAskDetail =>
      'Get a notification when your child presses Help. This needs notification access.';

  @override
  String get allow => 'Allow';

  @override
  String get notifyOff => 'Notifications are off';

  @override
  String get notifyOffHint =>
      'You will see a call for help only while the app is open. Tap to turn them on.';

  @override
  String get codeFailed =>
      'Could not get a code. Check your internet connection.';

  @override
  String get removePhoneAsk => 'Remove this phone?';

  @override
  String removePhoneDetail(Object name) {
    return 'This phone will leave $name\'s profile and can no longer send calls for help. A new code is needed to connect it again.';
  }

  @override
  String get remove => 'Remove';

  @override
  String get removePhoneFailed =>
      'The phone could not be removed yet. Check your internet connection.';

  @override
  String connectPhoneFor(Object name) {
    return '$name · Connect a phone';
  }

  @override
  String get connectedPhone => 'Connected phone';

  @override
  String connectedOn(Object day) {
    return 'Connected: $day';
  }

  @override
  String get phoneConnected => 'Phone connected';

  @override
  String get phoneConnectedHint => 'Continue the setup on your child\'s phone.';

  @override
  String get codeExpiredShort => 'The code has expired.';

  @override
  String get newCode => 'Get a new code';

  @override
  String get pairingSteps =>
      'Open the app on your child\'s phone, choose Child and enter this code. Then approve the connection here.';

  @override
  String get pairingCodeNote =>
      'The code is valid for 10 minutes and works once.';

  @override
  String helpNoticeTitle(Object name) {
    return '🆘 $name is asking for help';
  }

  @override
  String get helpNoticeBody =>
      'Open the app and let your child know you saw it.';

  @override
  String helpMistakeTitle(Object name) {
    return '$name pressed Help by mistake';
  }

  @override
  String get helpMistakeBody => 'Your child cancelled the call for help.';

  @override
  String helpMistakeToast(Object title) {
    return '$title. Your child cancelled the call for help.';
  }

  @override
  String newPhoneNotice(Object name) {
    return 'New phone for $name';
  }

  @override
  String get newPhoneNoticeBody =>
      'It wants to connect. Open the app to approve it.';

  @override
  String walkieNotice(Object name) {
    return '📻 $name is on the walkie';
  }

  @override
  String get walkieNoticeBody => 'Open the walkie to talk.';

  @override
  String walkieNoticeToast(Object name) {
    return '📻 $name is on the walkie, waiting for you';
  }

  @override
  String get talk => 'Talk';

  @override
  String get nameEmpty => 'The name cannot be empty.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get phoneNoAccount =>
      'No account uses this phone number. Log in with your email; you can add your number in Settings → Update my details.';

  @override
  String get currentPasswordWrong => 'The current password is wrong.';

  @override
  String get signInFirst => 'Log in first.';

  @override
  String get phoneInvalidExample =>
      'Enter a valid mobile number (e.g. 0555 123 45 67).';

  @override
  String get signInWrong => 'The email or password is wrong.';

  @override
  String get emailInUse => 'An account with this email already exists.';

  @override
  String get passwordWeak =>
      'The password is too weak; use at least 8 characters with letters and numbers.';

  @override
  String get signInAgainError => 'For security, log out and log in again.';

  @override
  String get codeWrong => 'The code is wrong. Try again.';

  @override
  String get codeExpired => 'The code has expired. Request a new one.';

  @override
  String get linkExpired => 'The link has expired. Request a new code.';

  @override
  String get linkInvalid =>
      'The link or code is not valid or was already used.';

  @override
  String get phoneInvalid => 'Enter a valid mobile number.';

  @override
  String get phoneInUse => 'This number belongs to another account.';

  @override
  String get phoneSignInOff =>
      'Phone verification is not available yet. Use your email.';

  @override
  String get smsLimit => 'The SMS limit has been reached. Try again later.';

  @override
  String get noInternet => 'No internet connection.';

  @override
  String get tooManyTries => 'Too many attempts. Try again later.';

  @override
  String unknownProblem(Object code) {
    return 'Something went wrong ($code).';
  }

  @override
  String get pairingCodeFailed => 'Could not create a pairing code. Try again.';

  @override
  String get codeInvalid => 'The code is not valid. Request a new one.';

  @override
  String codeWait(Object seconds) {
    return 'Wait $seconds seconds for a new code.';
  }

  @override
  String get passwordShort => 'The password must have at least 8 characters.';

  @override
  String get passwordNoLetter =>
      'The password must contain at least one letter.';

  @override
  String get passwordNoDigit =>
      'The password must contain at least one number.';

  @override
  String get pinEasy => 'This PIN is easy to guess, choose another one.';

  @override
  String get codeLocked => 'Too many wrong attempts. Request a new code.';

  @override
  String get demoNewEmail => '📧 New email';

  @override
  String get demoNewSms => '💬 New SMS';

  @override
  String demoCodeBody(Object code) {
    return 'Your Autism Support verification code: $code. Do not share it with anyone.';
  }

  @override
  String get talkOfferCalmVideo => 'We can watch a calm video.';

  @override
  String talkHello(Object name) {
    return 'Hello $name! I am Cloudy. How do you feel today? You can tell me or choose one of the pictures below.';
  }

  @override
  String talkHelloHappy(Object name) {
    return 'Hello $name! I am so glad to hear you are happy. What made you happy today?';
  }

  @override
  String talkHelloCalm(Object name) {
    return 'Hello $name. It is nice that you feel calm. Shall we chat a little?';
  }

  @override
  String talkHelloSad(Object name) {
    return 'Hello $name. You told me you feel sad. That is okay. I am here with you. We can breathe slowly together if you want.';
  }

  @override
  String talkHelloAngry(Object name) {
    return 'Hello $name. You feel angry. Being angry is a feeling too, and it is okay. Let\'s breathe slowly together.';
  }

  @override
  String talkHelloScared(Object name, Object offer) {
    return 'Hello $name. You told me you are scared. You are safe now, I am here. $offer';
  }

  @override
  String talkHelloTired(Object name, Object offer) {
    return 'Hello $name. You feel tired. Shall we rest a little? $offer';
  }

  @override
  String get talkOfferBreath => 'We can breathe slowly together if you want.';

  @override
  String get talkOfferFamily => 'You can talk to your family if you want.';

  @override
  String talkTellByWalkie(Object need) {
    return '$need You can tell your family on the walkie.';
  }

  @override
  String talkTellByHelp(Object need) {
    return '$need You can tell your family with the Help button.';
  }

  @override
  String get talkClosed =>
      'This section is closed right now. We can chat a little or breathe slowly together.';

  @override
  String get talkBoredNothing =>
      'Are you bored? You can tell me what you did today. Or we can breathe slowly together.';

  @override
  String get talkBored => 'Are you bored?';

  @override
  String get talkBoredGame => 'We can play a game together.';

  @override
  String get talkBoredVideo => 'We can watch a short video.';

  @override
  String get talkNegated =>
      'Thank you for telling me. How do you feel right now? You can choose one of the pictures below.';

  @override
  String get talkRefused =>
      'Okay, that is fine. I am here whenever you want. Do you want to tell me something else?';

  @override
  String get talkEmpty1 => 'I am listening. You can talk when you are ready.';

  @override
  String get talkEmpty2 =>
      'Take your time. You can choose one of the pictures below if you want.';

  @override
  String get talkNeedsHelp =>
      'Thank you for telling me. We can tell your family right now. You can press the Help button.';

  @override
  String get talkTooMuch =>
      'It may all be too much for you. That is okay. You can go to a quiet place or cover your ears. We can breathe together if you want.';

  @override
  String get talkSad1 =>
      'I understand that you feel sad. It is okay to be sad. I am here and I am listening.';

  @override
  String get talkSad2 =>
      'Thank you for telling me you are sad. You can tell me why if you want. Or we can breathe together.';

  @override
  String talkScared(Object offer) {
    return 'You told me you are scared. You are safe now. I am here. $offer';
  }

  @override
  String get talkAngry =>
      'You feel angry. Being angry is a feeling too, and it is okay. Let\'s breathe slowly together. Squeezing your hands and letting go can help too.';

  @override
  String get talkRestVideo =>
      'You can watch a calm video or close your eyes for a while.';

  @override
  String get talkRestEyes => 'You can close your eyes for a while.';

  @override
  String talkTired(Object offer) {
    return 'You are tired. A little rest feels good. $offer';
  }

  @override
  String get talkHungry => 'You may be hungry.';

  @override
  String get talkThirsty => 'You are thirsty. Drinking water feels good.';

  @override
  String get talkToilet => 'You need to go to the toilet.';

  @override
  String get talkHug =>
      'I am sending you a big, warm hug. Hugging your family feels good too.';

  @override
  String get talkMissFamily => 'You may be missing your family.';

  @override
  String get talkGames => 'Playing is a very nice idea! We can go to Games.';

  @override
  String get talkVideos =>
      'We can watch a video together. There are nice videos in Videos.';

  @override
  String get talkCalmDown =>
      'Let\'s calm down together. We will breathe in and out slowly.';

  @override
  String get talkAskPlay => 'Do you want to play a game together?';

  @override
  String get talkAskMore => 'Can you tell me a little more?';

  @override
  String get talkHappy1 =>
      'I am so glad to hear that! When you are happy, I am happy too. What did you like most today?';

  @override
  String talkHappy2(Object question) {
    return 'How nice! I imagine you smiling. $question';
  }

  @override
  String get talkLove => 'I love talking with you too.';

  @override
  String talkGreeting(Object name) {
    return 'Hello $name! It is so nice to see you. How are you today?';
  }

  @override
  String get talkWelcome =>
      'You are welcome. It is very nice to talk with you.';

  @override
  String talkGoodbye(Object name) {
    return 'Goodbye $name. I am here whenever you want.';
  }

  @override
  String get talkLetsStart => 'Great. Let\'s start.';

  @override
  String get talkWhatElse => 'Okay. What else do you want to tell me?';

  @override
  String get talkUnknown1 => 'I am listening. Can you tell me a little more?';

  @override
  String get talkUnknown2 =>
      'I see. Thank you for telling me. You can choose one of the pictures below if you want.';

  @override
  String get talkUnknown3 =>
      'It is very nice to talk with you. How do you feel right now?';

  @override
  String get guideHello => 'Hello.';

  @override
  String guideHelloName(Object name) {
    return 'Hello $name.';
  }

  @override
  String get guideIAmHere => 'I am Cloudy. I am here with you.';

  @override
  String get guideUntilFamily =>
      'Let\'s spend time together until your family comes.';

  @override
  String get guideWhatNow => 'What shall we do?';

  @override
  String get guideGlad => 'I am glad to hear that.';

  @override
  String get guideHeard => 'I heard you.';

  @override
  String get guideNoHurry => 'There is no hurry. I am here.';

  @override
  String get guideQuietly => 'I am quietly here with you.';

  @override
  String get guideStory => 'I will tell you a story. You only need to listen.';

  @override
  String get guideOkay => 'Okay, that is fine.';

  @override
  String get videoHandsAbout =>
      'Let us learn the steps of washing our hands, one by one.';

  @override
  String get videoTeethAbout => 'Let us brush our teeth step by step.';

  @override
  String get videoFeelingsAbout =>
      'Let us get to know happy, sad, angry, scared and calm faces.';

  @override
  String get videoBreathingAbout =>
      'Let us learn to calm down with slow breaths.';

  @override
  String get videoHelloAbout => 'How can we say hello when we meet someone?';

  @override
  String get voiceHeard => 'listened';
}
