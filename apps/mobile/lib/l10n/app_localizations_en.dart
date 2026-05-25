// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'cursimob';

  @override
  String get localeSwitch => 'Language';

  @override
  String get localeEnglish => 'English';

  @override
  String get localeSwedish => 'Svenska';

  @override
  String get login => 'Log in';

  @override
  String get register => 'Register';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get cursorKey => 'Cursor API key';

  @override
  String get cursorKeyHint => 'Paste your Cursor API key';

  @override
  String cursorKeyMasked(String suffix) {
    return 'Key ending in $suffix';
  }

  @override
  String get save => 'Save';

  @override
  String get sessions => 'Sessions';

  @override
  String get newSession => 'New session';

  @override
  String get chat => 'Chat';

  @override
  String get send => 'Send';

  @override
  String get stop => 'Stop';

  @override
  String get agentBusy => 'Agent is busy';

  @override
  String get onboardingTitle => 'Get started';

  @override
  String get onboardingStep1 => 'Create your account';

  @override
  String get onboardingStep2 => 'Add your Cursor API key';

  @override
  String get onboardingStep3 => 'Connect GitHub';

  @override
  String get onboardingStep4 => 'Pick a repo and branch';

  @override
  String get onboardingNext => 'Continue';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingFinish => 'Finish';

  @override
  String get reconnectGit => 'Reconnect GitHub';

  @override
  String get repo => 'Repository';

  @override
  String get branch => 'Branch';

  @override
  String get selectRepo => 'Select repository';

  @override
  String get selectBranch => 'Select branch';

  @override
  String get usage => 'Usage';

  @override
  String get budget => 'Budget';

  @override
  String get tokenCeiling => 'Token ceiling';

  @override
  String get plan => 'Plan';

  @override
  String get diff => 'Diff';

  @override
  String get prOpen => 'Open pull request';

  @override
  String prNumber(int number) {
    return 'PR #$number';
  }

  @override
  String get errors => 'Errors';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get errorNetwork => 'Network error. Check your connection.';

  @override
  String get errorUnauthorized => 'Please log in again';

  @override
  String get errorValidation => 'Please check your input';

  @override
  String get retry => 'Retry';

  @override
  String get logout => 'Log out';

  @override
  String get welcome => 'Welcome to cursimob';

  @override
  String get welcomeSubtitle => 'Run Cursor cloud agents from your phone';

  @override
  String get noSessions => 'No sessions yet';

  @override
  String get modelPicker => 'Model';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusRunning => 'Running';

  @override
  String get statusDone => 'Done';

  @override
  String get statusError => 'Error';

  @override
  String get composerHint => 'Ask the agent…';

  @override
  String get tokensIn => 'Tokens in';

  @override
  String get tokensOut => 'Tokens out';

  @override
  String get runCount => 'Runs';

  @override
  String get gitNotConnected => 'GitHub is not connected';

  @override
  String get gitConnected => 'GitHub connected';

  @override
  String get streamDisconnected => 'Connection lost. Tap retry to resume.';

  @override
  String get streamReconnecting => 'Reconnecting…';

  @override
  String get budgetSaved => 'Budget saved';

  @override
  String get keysSettings => 'API key';

  @override
  String get learnMore => 'Learn more';
}
