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
  String reportPlays(int count) {
    return 'Played $count times';
  }

  @override
  String reportCompleted(int count) {
    return 'finished $count times';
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
    return '$mistake · $count times';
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
      'Directions need your location. In iPhone Settings choose Otizm Destek → Location → \"While Using the App\".';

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
      'Games, videos and chat with Bulut close and reopen when they return. Help, Walkie, Cards, My Day and Calm always stay open.';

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
  String get calmSpeaking => 'Bulut is talking';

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
  String get calmHintQuiet => 'Tap to make Bulut quiet';

  @override
  String get calmHintWake => 'Tap to make Bulut talk';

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
}
