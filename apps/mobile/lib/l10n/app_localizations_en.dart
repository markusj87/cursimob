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
  String get localeSpanish => 'Español';

  @override
  String get localeFrench => 'Français';

  @override
  String get localeGerman => 'Deutsch';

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
  String get cursorKeyDelete => 'Remove API key';

  @override
  String get cursorKeyDeleteConfirmTitle => 'Remove API key?';

  @override
  String get cursorKeyDeleteConfirmBody =>
      'Your encrypted key will be deleted from the server. You can add a new one anytime.';

  @override
  String get cursorKeyDeleteConfirmAction => 'Remove';

  @override
  String get cursorKeyDeleteSuccess => 'API key removed';

  @override
  String get cursorKeyDeleteFailed => 'Could not remove API key';

  @override
  String get save => 'Save';

  @override
  String get apply => 'Apply';

  @override
  String get cancel => 'Cancel';

  @override
  String get done => 'Done';

  @override
  String get sessions => 'Sessions';

  @override
  String get sessionsSubtitle => 'Your Cursor cloud agent sessions';

  @override
  String get newSession => 'New session';

  @override
  String get newSessionShort => 'New';

  @override
  String get searchSessions => 'Search sessions';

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
  String onboardingStepCount(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingNext => 'Continue';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingFinish => 'Finish';

  @override
  String get onboardingWelcome => 'Welcome aboard';

  @override
  String get onboardingWelcomeBody =>
      'We\'ll walk you through three quick steps to get your first cloud session running.';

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
  String get searchRepos => 'Search repositories';

  @override
  String get noRepoMatches => 'No repositories match your search';

  @override
  String get searchBranches => 'Search branches';

  @override
  String get noBranchMatches => 'No branches match your search';

  @override
  String get branchManualHint => 'e.g. main';

  @override
  String get branchName => 'Branch name';

  @override
  String get branchesLoadFailed =>
      'Could not load branches automatically. Type the branch name below.';

  @override
  String get usage => 'Usage';

  @override
  String get usageSubtitle => 'Tokens consumed and run statistics';

  @override
  String get budget => 'Budget';

  @override
  String get budgetHint => 'We\'ll warn you when you reach the ceiling.';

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
  String get connectionErrorBody =>
      'Could not reach the cursimob server. Make sure the API is running and try again.';

  @override
  String get errorUnauthorized => 'Please log in again';

  @override
  String get errorValidation => 'Please check your input';

  @override
  String get errorAgentNotFound =>
      'This Cursor cloud agent is missing. Try sending your message again.';

  @override
  String get retry => 'Retry';

  @override
  String get logout => 'Log out';

  @override
  String get welcome => 'Run Cursor agents from anywhere';

  @override
  String get welcomeSubtitle =>
      'Spin up cloud sessions, review diffs and ship PRs from your phone.';

  @override
  String get loginSubtitle => 'Welcome back.';

  @override
  String get registerSubtitle => 'Create your cursimob account.';

  @override
  String get loginCta => 'Don\'t have an account?';

  @override
  String get registerCta => 'Already have an account?';

  @override
  String get noSessions => 'No sessions yet';

  @override
  String get noSessionsBody =>
      'Start a new session to send your first prompt to a Cursor cloud agent.';

  @override
  String get modelPicker => 'Model';

  @override
  String get searchModels => 'Search models';

  @override
  String get noModelMatches => 'No models match your search';

  @override
  String get modelAuto => 'Auto';

  @override
  String get modelAutoDescription =>
      'Let Cursor pick the best model for the prompt.';

  @override
  String get modelParameters => 'Parameters';

  @override
  String get statusQueued => 'Queued';

  @override
  String get statusRunning => 'Running';

  @override
  String get statusDone => 'Done';

  @override
  String get statusError => 'Error';

  @override
  String get statusIdle => 'Idle';

  @override
  String get composerHint => 'Message your agent…';

  @override
  String get composerAdd => 'Add context';

  @override
  String get composerModeAgent => 'Agent';

  @override
  String get composerModePlan => 'Plan';

  @override
  String get composerModeAsk => 'Ask';

  @override
  String get composerModeDebug => 'Debug';

  @override
  String get composerAttachImage => 'Image';

  @override
  String get composerSkillsTitle => 'Skills';

  @override
  String get chatThinking => 'Thinking';

  @override
  String get chatWorking => 'Working';

  @override
  String get chatThoughtComplete => 'Finished thinking';

  @override
  String chatThoughtForSeconds(int seconds) {
    return 'Thought for ${seconds}s';
  }

  @override
  String chatActivitySteps(int completed, int total) {
    return '$completed of $total steps';
  }

  @override
  String get chatEmptyTitle => 'Ask anything';

  @override
  String get chatEmptyBody =>
      'Describe what you want the agent to do. It can read code, edit files and open PRs.';

  @override
  String get scrollToBottom => 'Scroll to latest messages';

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
  String get gitConnectHelp =>
      'GitHub is linked on your Cursor account at cursor.com — not inside this app. Cloud agents clone repos through that Cursor integration.';

  @override
  String get gitConnectHint =>
      'Connect GitHub in Cursor, then tap Check again.';

  @override
  String get openCursorIntegrations => 'Open Cursor settings';

  @override
  String get checkGitAgain => 'Check again';

  @override
  String get streamDisconnected => 'Connection lost. Tap retry to resume.';

  @override
  String get streamReconnecting => 'Reconnecting…';

  @override
  String get budgetSaved => 'Budget saved';

  @override
  String usagePeriodDays(int days) {
    return 'Last $days days';
  }

  @override
  String usagePeriodRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get usageTotalTokens => 'Total tokens';

  @override
  String get usageEstimatedCost => 'Estimated cost';

  @override
  String get usageNoCostData =>
      'Cost data is not available for these runs yet.';

  @override
  String usageBudgetProgress(String used, String ceiling) {
    return '$used / $ceiling tokens';
  }

  @override
  String usageBudgetPercent(int percent) {
    return '$percent% of daily budget';
  }

  @override
  String get usageBudgetUnset =>
      'Set a daily token ceiling to track usage in this app.';

  @override
  String get usageRecentRuns => 'Recent runs';

  @override
  String usageRecentRunsCount(int count) {
    return '$count runs in this period';
  }

  @override
  String get usageLoadMoreRuns => 'Load more runs';

  @override
  String get usageNoRuns => 'No runs in this period yet.';

  @override
  String usageRunTokens(String input, String output) {
    return '$input in · $output out';
  }

  @override
  String usageRunCost(String cost) {
    return '$cost';
  }

  @override
  String get cursorPlanManage => 'Manage plan & on-demand';

  @override
  String get cursorPlanManageSubtitle =>
      'Open Cursor settings for billing and plan usage';

  @override
  String get cursorAccountSection => 'Cursor account';

  @override
  String get keysSettings => 'API key';

  @override
  String get learnMore => 'Learn more';

  @override
  String get settings => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsPreferences => 'Preferences';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeSystem => 'Match system';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsCursorKey => 'Cursor API key';

  @override
  String get settingsCursorKeySubtitle => 'Manage the key used to run agents';

  @override
  String get settingsUsage => 'Usage & budget';

  @override
  String get settingsUsageSubtitle => 'Tokens consumed and budget controls';

  @override
  String get settingsLogoutTitle => 'Log out';

  @override
  String get settingsLogoutSubtitle => 'Sign out of this device';

  @override
  String get settingsAppVersion => 'App version';

  @override
  String get settingsLegal => 'Legal';

  @override
  String get settingsPrivacy => 'Privacy policy';

  @override
  String get settingsTerms => 'Terms of service';

  @override
  String get settingsThirdParty => 'Third-party services';

  @override
  String get settingsThirdPartySubtitle =>
      'Cursor runs agents under its own terms and privacy policy';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Permanently remove your account and stored data';

  @override
  String get settingsDeleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get settingsDeleteAccountConfirmBody =>
      'This permanently deletes your account, encrypted Cursor key, sessions, and chat history. This cannot be undone.';

  @override
  String get settingsDeleteAccountConfirmAction => 'Delete account';

  @override
  String get settingsDeleteAccountPasswordHint =>
      'Enter your password to confirm';

  @override
  String get settingsDeleteAccountFailed =>
      'Could not delete account. Check your password and try again.';

  @override
  String get registerLegalConsentLead => 'I agree to the';

  @override
  String get registerLegalConsentAnd => 'and';

  @override
  String get registerAcceptRequired => 'Accept the terms to continue';

  @override
  String get legalLoadFailed => 'Could not load this document';

  @override
  String get viewAll => 'View all';

  @override
  String get agentsRecent => 'Recent';

  @override
  String get agentsAll => 'All sessions';

  @override
  String get sessionExpired => 'Session expired. Please log in again.';

  @override
  String get messageCopied => 'Message copied to clipboard';

  @override
  String get settingsCursimobAccount => 'cursimob account';

  @override
  String settingsVersionFooter(String appName, String version) {
    return '$appName · v$version';
  }

  @override
  String get archiveSession => 'Archive session';

  @override
  String get archiveSessionTitle => 'Archive this session?';

  @override
  String get archiveSessionBody =>
      'This removes the session from your list. You can start a new one anytime.';

  @override
  String get archiveSessionConfirm => 'Archive';
}
