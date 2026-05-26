import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_sv.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('sv'),
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'cursimob'**
  String get appTitle;

  /// Locale switch label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get localeSwitch;

  /// No description provided for @localeEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get localeEnglish;

  /// No description provided for @localeSwedish.
  ///
  /// In en, this message translates to:
  /// **'Svenska'**
  String get localeSwedish;

  /// No description provided for @localeSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get localeSpanish;

  /// No description provided for @localeFrench.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get localeFrench;

  /// No description provided for @localeGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get localeGerman;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @cursorKey.
  ///
  /// In en, this message translates to:
  /// **'Cursor API key'**
  String get cursorKey;

  /// No description provided for @cursorKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your Cursor API key'**
  String get cursorKeyHint;

  /// No description provided for @cursorKeyMasked.
  ///
  /// In en, this message translates to:
  /// **'Key ending in {suffix}'**
  String cursorKeyMasked(String suffix);

  /// No description provided for @cursorKeyDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove API key'**
  String get cursorKeyDelete;

  /// No description provided for @cursorKeyDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove API key?'**
  String get cursorKeyDeleteConfirmTitle;

  /// No description provided for @cursorKeyDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your encrypted key will be deleted from the server. You can add a new one anytime.'**
  String get cursorKeyDeleteConfirmBody;

  /// No description provided for @cursorKeyDeleteConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get cursorKeyDeleteConfirmAction;

  /// No description provided for @cursorKeyDeleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'API key removed'**
  String get cursorKeyDeleteSuccess;

  /// No description provided for @cursorKeyDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove API key'**
  String get cursorKeyDeleteFailed;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @sessions.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessions;

  /// No description provided for @sessionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your Cursor cloud agent sessions'**
  String get sessionsSubtitle;

  /// No description provided for @newSession.
  ///
  /// In en, this message translates to:
  /// **'New session'**
  String get newSession;

  /// No description provided for @newSessionShort.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newSessionShort;

  /// No description provided for @searchSessions.
  ///
  /// In en, this message translates to:
  /// **'Search sessions'**
  String get searchSessions;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @agentBusy.
  ///
  /// In en, this message translates to:
  /// **'Agent is busy'**
  String get agentBusy;

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingTitle;

  /// No description provided for @onboardingStep1.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get onboardingStep1;

  /// No description provided for @onboardingStep2.
  ///
  /// In en, this message translates to:
  /// **'Add your Cursor API key'**
  String get onboardingStep2;

  /// No description provided for @onboardingStep3.
  ///
  /// In en, this message translates to:
  /// **'Connect GitHub'**
  String get onboardingStep3;

  /// No description provided for @onboardingStep4.
  ///
  /// In en, this message translates to:
  /// **'Pick a repo and branch'**
  String get onboardingStep4;

  /// No description provided for @onboardingStepCount.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepCount(int current, int total);

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// No description provided for @onboardingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get onboardingFinish;

  /// No description provided for @onboardingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome aboard'**
  String get onboardingWelcome;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'We\'ll walk you through three quick steps to get your first cloud session running.'**
  String get onboardingWelcomeBody;

  /// No description provided for @reconnectGit.
  ///
  /// In en, this message translates to:
  /// **'Reconnect GitHub'**
  String get reconnectGit;

  /// No description provided for @repo.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get repo;

  /// No description provided for @branch.
  ///
  /// In en, this message translates to:
  /// **'Branch'**
  String get branch;

  /// No description provided for @selectRepo.
  ///
  /// In en, this message translates to:
  /// **'Select repository'**
  String get selectRepo;

  /// No description provided for @selectBranch.
  ///
  /// In en, this message translates to:
  /// **'Select branch'**
  String get selectBranch;

  /// No description provided for @searchRepos.
  ///
  /// In en, this message translates to:
  /// **'Search repositories'**
  String get searchRepos;

  /// No description provided for @noRepoMatches.
  ///
  /// In en, this message translates to:
  /// **'No repositories match your search'**
  String get noRepoMatches;

  /// No description provided for @searchBranches.
  ///
  /// In en, this message translates to:
  /// **'Search branches'**
  String get searchBranches;

  /// No description provided for @noBranchMatches.
  ///
  /// In en, this message translates to:
  /// **'No branches match your search'**
  String get noBranchMatches;

  /// No description provided for @branchManualHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. main'**
  String get branchManualHint;

  /// No description provided for @branchName.
  ///
  /// In en, this message translates to:
  /// **'Branch name'**
  String get branchName;

  /// No description provided for @branchesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load branches automatically. Type the branch name below.'**
  String get branchesLoadFailed;

  /// No description provided for @usage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get usage;

  /// No description provided for @usageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tokens consumed and run statistics'**
  String get usageSubtitle;

  /// No description provided for @budget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get budget;

  /// No description provided for @budgetHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll warn you when you reach the ceiling.'**
  String get budgetHint;

  /// No description provided for @tokenCeiling.
  ///
  /// In en, this message translates to:
  /// **'Token ceiling'**
  String get tokenCeiling;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// No description provided for @diff.
  ///
  /// In en, this message translates to:
  /// **'Diff'**
  String get diff;

  /// No description provided for @prOpen.
  ///
  /// In en, this message translates to:
  /// **'Open pull request'**
  String get prOpen;

  /// No description provided for @prNumber.
  ///
  /// In en, this message translates to:
  /// **'PR #{number}'**
  String prNumber(int number);

  /// No description provided for @errors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get errors;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your connection.'**
  String get errorNetwork;

  /// No description provided for @connectionErrorBody.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the cursimob server. Make sure the API is running and try again.'**
  String get connectionErrorBody;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Please log in again'**
  String get errorUnauthorized;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check your input'**
  String get errorValidation;

  /// No description provided for @errorAgentNotFound.
  ///
  /// In en, this message translates to:
  /// **'This Cursor cloud agent is missing. Try sending your message again.'**
  String get errorAgentNotFound;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Run Cursor agents from anywhere'**
  String get welcome;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Spin up cloud sessions, review diffs and ship PRs from your phone.'**
  String get welcomeSubtitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back.'**
  String get loginSubtitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your cursimob account.'**
  String get registerSubtitle;

  /// No description provided for @loginCta.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get loginCta;

  /// No description provided for @registerCta.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get registerCta;

  /// No description provided for @noSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet'**
  String get noSessions;

  /// No description provided for @noSessionsBody.
  ///
  /// In en, this message translates to:
  /// **'Start a new session to send your first prompt to a Cursor cloud agent.'**
  String get noSessionsBody;

  /// No description provided for @modelPicker.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get modelPicker;

  /// No description provided for @searchModels.
  ///
  /// In en, this message translates to:
  /// **'Search models'**
  String get searchModels;

  /// No description provided for @noModelMatches.
  ///
  /// In en, this message translates to:
  /// **'No models match your search'**
  String get noModelMatches;

  /// No description provided for @modelAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get modelAuto;

  /// No description provided for @modelAutoDescription.
  ///
  /// In en, this message translates to:
  /// **'Let Cursor pick the best model for the prompt.'**
  String get modelAutoDescription;

  /// No description provided for @modelParameters.
  ///
  /// In en, this message translates to:
  /// **'Parameters'**
  String get modelParameters;

  /// No description provided for @statusQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get statusQueued;

  /// No description provided for @statusRunning.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get statusRunning;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get statusError;

  /// No description provided for @statusIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get statusIdle;

  /// No description provided for @composerHint.
  ///
  /// In en, this message translates to:
  /// **'Message your agent…'**
  String get composerHint;

  /// No description provided for @composerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add context'**
  String get composerAdd;

  /// No description provided for @composerModeAgent.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get composerModeAgent;

  /// No description provided for @composerModePlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get composerModePlan;

  /// No description provided for @composerModeAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get composerModeAsk;

  /// No description provided for @composerModeDebug.
  ///
  /// In en, this message translates to:
  /// **'Debug'**
  String get composerModeDebug;

  /// No description provided for @composerAttachImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get composerAttachImage;

  /// No description provided for @composerSkillsTitle.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get composerSkillsTitle;

  /// No description provided for @chatThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get chatThinking;

  /// No description provided for @chatWorking.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get chatWorking;

  /// No description provided for @chatThoughtComplete.
  ///
  /// In en, this message translates to:
  /// **'Finished thinking'**
  String get chatThoughtComplete;

  /// No description provided for @chatThoughtForSeconds.
  ///
  /// In en, this message translates to:
  /// **'Thought for {seconds}s'**
  String chatThoughtForSeconds(int seconds);

  /// No description provided for @chatActivitySteps.
  ///
  /// In en, this message translates to:
  /// **'{completed} of {total} steps'**
  String chatActivitySteps(int completed, int total);

  /// No description provided for @chatEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask anything'**
  String get chatEmptyTitle;

  /// No description provided for @chatEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Describe what you want the agent to do. It can read code, edit files and open PRs.'**
  String get chatEmptyBody;

  /// No description provided for @scrollToBottom.
  ///
  /// In en, this message translates to:
  /// **'Scroll to latest messages'**
  String get scrollToBottom;

  /// No description provided for @tokensIn.
  ///
  /// In en, this message translates to:
  /// **'Tokens in'**
  String get tokensIn;

  /// No description provided for @tokensOut.
  ///
  /// In en, this message translates to:
  /// **'Tokens out'**
  String get tokensOut;

  /// No description provided for @runCount.
  ///
  /// In en, this message translates to:
  /// **'Runs'**
  String get runCount;

  /// No description provided for @gitNotConnected.
  ///
  /// In en, this message translates to:
  /// **'GitHub is not connected'**
  String get gitNotConnected;

  /// No description provided for @gitConnected.
  ///
  /// In en, this message translates to:
  /// **'GitHub connected'**
  String get gitConnected;

  /// No description provided for @gitConnectHelp.
  ///
  /// In en, this message translates to:
  /// **'GitHub is linked on your Cursor account at cursor.com — not inside this app. Cloud agents clone repos through that Cursor integration.'**
  String get gitConnectHelp;

  /// No description provided for @gitConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Connect GitHub in Cursor, then tap Check again.'**
  String get gitConnectHint;

  /// No description provided for @openCursorIntegrations.
  ///
  /// In en, this message translates to:
  /// **'Open Cursor settings'**
  String get openCursorIntegrations;

  /// No description provided for @checkGitAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get checkGitAgain;

  /// No description provided for @streamDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Connection lost. Tap retry to resume.'**
  String get streamDisconnected;

  /// No description provided for @streamReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get streamReconnecting;

  /// No description provided for @budgetSaved.
  ///
  /// In en, this message translates to:
  /// **'Budget saved'**
  String get budgetSaved;

  /// No description provided for @usagePeriodDays.
  ///
  /// In en, this message translates to:
  /// **'Last {days} days'**
  String usagePeriodDays(int days);

  /// No description provided for @usagePeriodRange.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String usagePeriodRange(String start, String end);

  /// No description provided for @usageTotalTokens.
  ///
  /// In en, this message translates to:
  /// **'Total tokens'**
  String get usageTotalTokens;

  /// No description provided for @usageEstimatedCost.
  ///
  /// In en, this message translates to:
  /// **'Estimated cost'**
  String get usageEstimatedCost;

  /// No description provided for @usageNoCostData.
  ///
  /// In en, this message translates to:
  /// **'Cost data is not available for these runs yet.'**
  String get usageNoCostData;

  /// No description provided for @usageBudgetProgress.
  ///
  /// In en, this message translates to:
  /// **'{used} / {ceiling} tokens'**
  String usageBudgetProgress(String used, String ceiling);

  /// No description provided for @usageBudgetPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of daily budget'**
  String usageBudgetPercent(int percent);

  /// No description provided for @usageBudgetUnset.
  ///
  /// In en, this message translates to:
  /// **'Set a daily token ceiling to track usage in this app.'**
  String get usageBudgetUnset;

  /// No description provided for @usageRecentRuns.
  ///
  /// In en, this message translates to:
  /// **'Recent runs'**
  String get usageRecentRuns;

  /// No description provided for @usageRecentRunsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} runs in this period'**
  String usageRecentRunsCount(int count);

  /// No description provided for @usageLoadMoreRuns.
  ///
  /// In en, this message translates to:
  /// **'Load more runs'**
  String get usageLoadMoreRuns;

  /// No description provided for @usageNoRuns.
  ///
  /// In en, this message translates to:
  /// **'No runs in this period yet.'**
  String get usageNoRuns;

  /// No description provided for @usageRunTokens.
  ///
  /// In en, this message translates to:
  /// **'{input} in · {output} out'**
  String usageRunTokens(String input, String output);

  /// No description provided for @usageRunCost.
  ///
  /// In en, this message translates to:
  /// **'{cost}'**
  String usageRunCost(String cost);

  /// No description provided for @cursorPlanManage.
  ///
  /// In en, this message translates to:
  /// **'Manage plan & on-demand'**
  String get cursorPlanManage;

  /// No description provided for @cursorPlanManageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Open Cursor settings for billing and plan usage'**
  String get cursorPlanManageSubtitle;

  /// No description provided for @cursorAccountSection.
  ///
  /// In en, this message translates to:
  /// **'Cursor account'**
  String get cursorAccountSection;

  /// No description provided for @keysSettings.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get keysSettings;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get learnMore;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Match system'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsCursorKey.
  ///
  /// In en, this message translates to:
  /// **'Cursor API key'**
  String get settingsCursorKey;

  /// No description provided for @settingsCursorKeySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage the key used to run agents'**
  String get settingsCursorKeySubtitle;

  /// No description provided for @settingsUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage & budget'**
  String get settingsUsage;

  /// No description provided for @settingsUsageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tokens consumed and budget controls'**
  String get settingsUsageSubtitle;

  /// No description provided for @settingsLogoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get settingsLogoutTitle;

  /// No description provided for @settingsLogoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this device'**
  String get settingsLogoutSubtitle;

  /// No description provided for @settingsAppVersion.
  ///
  /// In en, this message translates to:
  /// **'App version'**
  String get settingsAppVersion;

  /// No description provided for @settingsLegal.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get settingsLegal;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get settingsTerms;

  /// No description provided for @settingsThirdParty.
  ///
  /// In en, this message translates to:
  /// **'Third-party services'**
  String get settingsThirdParty;

  /// No description provided for @settingsThirdPartySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cursor runs agents under its own terms and privacy policy'**
  String get settingsThirdPartySubtitle;

  /// No description provided for @settingsDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// No description provided for @settingsDeleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently remove your account and stored data'**
  String get settingsDeleteAccountSubtitle;

  /// No description provided for @settingsDeleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get settingsDeleteAccountConfirmTitle;

  /// No description provided for @settingsDeleteAccountConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account, encrypted Cursor key, sessions, and chat history. This cannot be undone.'**
  String get settingsDeleteAccountConfirmBody;

  /// No description provided for @settingsDeleteAccountConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccountConfirmAction;

  /// No description provided for @settingsDeleteAccountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm'**
  String get settingsDeleteAccountPasswordHint;

  /// No description provided for @settingsDeleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete account. Check your password and try again.'**
  String get settingsDeleteAccountFailed;

  /// No description provided for @registerLegalConsentLead.
  ///
  /// In en, this message translates to:
  /// **'I agree to the'**
  String get registerLegalConsentLead;

  /// No description provided for @registerLegalConsentAnd.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get registerLegalConsentAnd;

  /// No description provided for @registerAcceptRequired.
  ///
  /// In en, this message translates to:
  /// **'Accept the terms to continue'**
  String get registerAcceptRequired;

  /// No description provided for @legalLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this document'**
  String get legalLoadFailed;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @agentsRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get agentsRecent;

  /// No description provided for @agentsAll.
  ///
  /// In en, this message translates to:
  /// **'All sessions'**
  String get agentsAll;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @messageCopied.
  ///
  /// In en, this message translates to:
  /// **'Message copied to clipboard'**
  String get messageCopied;

  /// No description provided for @settingsCursimobAccount.
  ///
  /// In en, this message translates to:
  /// **'cursimob account'**
  String get settingsCursimobAccount;

  /// No description provided for @settingsVersionFooter.
  ///
  /// In en, this message translates to:
  /// **'{appName} · v{version}'**
  String settingsVersionFooter(String appName, String version);

  /// No description provided for @archiveSession.
  ///
  /// In en, this message translates to:
  /// **'Archive session'**
  String get archiveSession;

  /// No description provided for @archiveSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive this session?'**
  String get archiveSessionTitle;

  /// No description provided for @archiveSessionBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the session from your list. You can start a new one anytime.'**
  String get archiveSessionBody;

  /// No description provided for @archiveSessionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archiveSessionConfirm;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'sv'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'sv':
      return AppLocalizationsSv();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
