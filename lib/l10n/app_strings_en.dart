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
}
