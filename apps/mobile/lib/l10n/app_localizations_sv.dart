// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get appTitle => 'cursimob';

  @override
  String get localeSwitch => 'Språk';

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
  String get login => 'Logga in';

  @override
  String get register => 'Registrera';

  @override
  String get email => 'E-post';

  @override
  String get password => 'Lösenord';

  @override
  String get cursorKey => 'Cursor API-nyckel';

  @override
  String get cursorKeyHint => 'Klistra in din Cursor API-nyckel';

  @override
  String cursorKeyMasked(String suffix) {
    return 'Nyckel som slutar på $suffix';
  }

  @override
  String get cursorKeyDelete => 'Ta bort API-nyckel';

  @override
  String get cursorKeyDeleteConfirmTitle => 'Ta bort API-nyckel?';

  @override
  String get cursorKeyDeleteConfirmBody =>
      'Din krypterade nyckel raderas från servern. Du kan lägga till en ny när som helst.';

  @override
  String get cursorKeyDeleteConfirmAction => 'Ta bort';

  @override
  String get cursorKeyDeleteSuccess => 'API-nyckel borttagen';

  @override
  String get cursorKeyDeleteFailed => 'Kunde inte ta bort API-nyckeln';

  @override
  String get save => 'Spara';

  @override
  String get apply => 'Använd';

  @override
  String get cancel => 'Avbryt';

  @override
  String get done => 'Klar';

  @override
  String get sessions => 'Sessioner';

  @override
  String get sessionsSubtitle => 'Dina Cursor-molnagentsessioner';

  @override
  String get newSession => 'Ny session';

  @override
  String get newSessionShort => 'Ny';

  @override
  String get searchSessions => 'Sök sessioner';

  @override
  String get chat => 'Chatt';

  @override
  String get send => 'Skicka';

  @override
  String get stop => 'Stoppa';

  @override
  String get agentBusy => 'Agenten är upptagen';

  @override
  String get onboardingTitle => 'Kom igång';

  @override
  String get onboardingStep1 => 'Skapa ditt konto';

  @override
  String get onboardingStep2 => 'Lägg till din Cursor API-nyckel';

  @override
  String get onboardingStep3 => 'Anslut GitHub';

  @override
  String get onboardingStep4 => 'Välj repo och branch';

  @override
  String onboardingStepCount(int current, int total) {
    return 'Steg $current av $total';
  }

  @override
  String get onboardingNext => 'Fortsätt';

  @override
  String get onboardingBack => 'Tillbaka';

  @override
  String get onboardingFinish => 'Slutför';

  @override
  String get onboardingWelcome => 'Välkommen ombord';

  @override
  String get onboardingWelcomeBody =>
      'Vi går igenom tre snabba steg så att du kan starta din första molnsession.';

  @override
  String get reconnectGit => 'Återanslut GitHub';

  @override
  String get repo => 'Repository';

  @override
  String get branch => 'Branch';

  @override
  String get selectRepo => 'Välj repository';

  @override
  String get selectBranch => 'Välj branch';

  @override
  String get searchRepos => 'Sök repositories';

  @override
  String get noRepoMatches => 'Inga repositories matchar sökningen';

  @override
  String get searchBranches => 'Sök branches';

  @override
  String get noBranchMatches => 'Inga branches matchar sökningen';

  @override
  String get branchManualHint => 't.ex. main';

  @override
  String get branchName => 'Branch-namn';

  @override
  String get branchesLoadFailed =>
      'Kunde inte hämta branches automatiskt. Skriv branch-namnet nedan.';

  @override
  String get usage => 'Användning';

  @override
  String get usageSubtitle => 'Förbrukade tokens och körstatistik';

  @override
  String get budget => 'Budget';

  @override
  String get budgetHint => 'Vi varnar dig när du når taket.';

  @override
  String get tokenCeiling => 'Token-tak';

  @override
  String get plan => 'Plan';

  @override
  String get diff => 'Diff';

  @override
  String get prOpen => 'Öppna pull request';

  @override
  String prNumber(int number) {
    return 'PR #$number';
  }

  @override
  String get errors => 'Fel';

  @override
  String get errorGeneric => 'Något gick fel';

  @override
  String get errorNetwork => 'Nätverksfel. Kontrollera din anslutning.';

  @override
  String get connectionErrorBody =>
      'Kunde inte nå cursimob-servern. Kontrollera att API:et körs och försök igen.';

  @override
  String get errorUnauthorized => 'Logga in igen';

  @override
  String get errorValidation => 'Kontrollera dina uppgifter';

  @override
  String get errorAgentNotFound =>
      'Cursor-agenten saknas. Försök skicka meddelandet igen.';

  @override
  String get retry => 'Försök igen';

  @override
  String get logout => 'Logga ut';

  @override
  String get welcome => 'Kör Cursor-agenter var som helst';

  @override
  String get welcomeSubtitle =>
      'Starta molnsessioner, granska diffar och skeppa PR:er direkt från mobilen.';

  @override
  String get loginSubtitle => 'Välkommen tillbaka.';

  @override
  String get registerSubtitle => 'Skapa ditt cursimob-konto.';

  @override
  String get loginCta => 'Inget konto?';

  @override
  String get registerCta => 'Har du redan ett konto?';

  @override
  String get noSessions => 'Inga sessioner ännu';

  @override
  String get noSessionsBody =>
      'Starta en ny session för att skicka din första prompt till en Cursor-molnagent.';

  @override
  String get modelPicker => 'Modell';

  @override
  String get searchModels => 'Sök modeller';

  @override
  String get noModelMatches => 'Inga modeller matchar sökningen';

  @override
  String get modelAuto => 'Auto';

  @override
  String get modelAutoDescription =>
      'Låt Cursor välja bästa modell för prompten.';

  @override
  String get modelParameters => 'Inställningar';

  @override
  String get statusQueued => 'I kö';

  @override
  String get statusRunning => 'Kör';

  @override
  String get statusDone => 'Klar';

  @override
  String get statusError => 'Fel';

  @override
  String get statusIdle => 'Vilar';

  @override
  String get composerHint => 'Skriv till din agent…';

  @override
  String get composerAdd => 'Lägg till kontext';

  @override
  String get composerModeAgent => 'Agent';

  @override
  String get composerModePlan => 'Plan';

  @override
  String get composerModeAsk => 'Ask';

  @override
  String get composerModeDebug => 'Debug';

  @override
  String get composerAttachImage => 'Bild';

  @override
  String get composerSkillsTitle => 'Skills';

  @override
  String get chatThinking => 'Tänker';

  @override
  String get chatWorking => 'Arbetar';

  @override
  String get chatThoughtComplete => 'Tänkte klart';

  @override
  String chatThoughtForSeconds(int seconds) {
    return 'Tänkte i ${seconds}s';
  }

  @override
  String chatActivitySteps(int completed, int total) {
    return '$completed av $total steg';
  }

  @override
  String get chatEmptyTitle => 'Fråga vad som helst';

  @override
  String get chatEmptyBody =>
      'Beskriv vad du vill att agenten ska göra. Den läser kod, redigerar filer och öppnar PR:er.';

  @override
  String get scrollToBottom => 'Scrolla till senaste meddelanden';

  @override
  String get tokensIn => 'Tokens in';

  @override
  String get tokensOut => 'Tokens ut';

  @override
  String get runCount => 'Körningar';

  @override
  String get gitNotConnected => 'GitHub är inte ansluten';

  @override
  String get gitConnected => 'GitHub ansluten';

  @override
  String get gitConnectHelp =>
      'GitHub kopplas på ditt Cursor-konto på cursor.com — inte i den här appen. Cloud agents klonar repos via den Cursor-kopplingen.';

  @override
  String get gitConnectHint =>
      'Koppla GitHub i Cursor och tryck sedan Kontrollera igen.';

  @override
  String get openCursorIntegrations => 'Öppna Cursor-inställningar';

  @override
  String get checkGitAgain => 'Kontrollera igen';

  @override
  String get streamDisconnected => 'Anslutningen bröts. Tryck försök igen.';

  @override
  String get streamReconnecting => 'Återansluter…';

  @override
  String get budgetSaved => 'Budget sparad';

  @override
  String usagePeriodDays(int days) {
    return 'Senaste $days dagarna';
  }

  @override
  String usagePeriodRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get usageTotalTokens => 'Totalt tokens';

  @override
  String get usageEstimatedCost => 'Uppskattad kostnad';

  @override
  String get usageNoCostData => 'Kostnadsdata saknas ännu för dessa körningar.';

  @override
  String usageBudgetProgress(String used, String ceiling) {
    return '$used / $ceiling tokens';
  }

  @override
  String usageBudgetPercent(int percent) {
    return '$percent% av daglig budget';
  }

  @override
  String get usageBudgetUnset =>
      'Sätt ett dagligt token-tak för att följa användning i appen.';

  @override
  String get usageRecentRuns => 'Senaste körningar';

  @override
  String usageRecentRunsCount(int count) {
    return '$count körningar under perioden';
  }

  @override
  String get usageLoadMoreRuns => 'Visa fler körningar';

  @override
  String get usageNoRuns => 'Inga körningar i den här perioden ännu.';

  @override
  String usageRunTokens(String input, String output) {
    return '$input in · $output ut';
  }

  @override
  String usageRunCost(String cost) {
    return '$cost';
  }

  @override
  String get cursorPlanManage => 'Hantera plan & on-demand';

  @override
  String get cursorPlanManageSubtitle =>
      'Öppna Cursor-inställningar för fakturering och plananvändning';

  @override
  String get cursorAccountSection => 'Cursor-konto';

  @override
  String get keysSettings => 'API-nyckel';

  @override
  String get learnMore => 'Läs mer';

  @override
  String get settings => 'Inställningar';

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsPreferences => 'Inställningar';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Följ systemet';

  @override
  String get settingsThemeLight => 'Ljust';

  @override
  String get settingsThemeDark => 'Mörkt';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsCursorKey => 'Cursor API-nyckel';

  @override
  String get settingsCursorKeySubtitle => 'Hantera nyckeln som kör agenter';

  @override
  String get settingsUsage => 'Användning & budget';

  @override
  String get settingsUsageSubtitle => 'Förbrukade tokens och budgetkontroller';

  @override
  String get settingsLogoutTitle => 'Logga ut';

  @override
  String get settingsLogoutSubtitle => 'Logga ut från den här enheten';

  @override
  String get settingsAppVersion => 'Appversion';

  @override
  String get settingsLegal => 'Juridiskt';

  @override
  String get settingsPrivacy => 'Integritetspolicy';

  @override
  String get settingsTerms => 'Användarvillkor';

  @override
  String get settingsThirdParty => 'Tredjepartstjänster';

  @override
  String get settingsThirdPartySubtitle =>
      'Cursor kör agenter enligt egna villkor och integritetspolicy';

  @override
  String get settingsDeleteAccount => 'Radera konto';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Ta bort ditt konto och lagrad data permanent';

  @override
  String get settingsDeleteAccountConfirmTitle => 'Radera ditt konto?';

  @override
  String get settingsDeleteAccountConfirmBody =>
      'Detta raderar permanent ditt konto, krypterade Cursor-nyckel, sessioner och chatthistorik. Det går inte att ångra.';

  @override
  String get settingsDeleteAccountConfirmAction => 'Radera konto';

  @override
  String get settingsDeleteAccountPasswordHint =>
      'Ange ditt lösenord för att bekräfta';

  @override
  String get settingsDeleteAccountFailed =>
      'Kunde inte radera kontot. Kontrollera lösenordet och försök igen.';

  @override
  String get registerLegalConsentLead => 'Jag godkänner';

  @override
  String get registerLegalConsentAnd => 'och';

  @override
  String get registerAcceptRequired => 'Godkänn villkoren för att fortsätta';

  @override
  String get legalLoadFailed => 'Kunde inte ladda dokumentet';

  @override
  String get viewAll => 'Visa alla';

  @override
  String get agentsRecent => 'Senaste';

  @override
  String get agentsAll => 'Alla sessioner';

  @override
  String get sessionExpired => 'Sessionen har gått ut. Logga in igen.';

  @override
  String get messageCopied => 'Meddelande kopierat till urklipp';

  @override
  String get settingsCursimobAccount => 'cursimob-konto';

  @override
  String settingsVersionFooter(String appName, String version) {
    return '$appName · v$version';
  }

  @override
  String get archiveSession => 'Arkivera session';

  @override
  String get archiveSessionTitle => 'Arkivera den här sessionen?';

  @override
  String get archiveSessionBody =>
      'Detta tar bort sessionen från listan. Du kan starta en ny när som helst.';

  @override
  String get archiveSessionConfirm => 'Arkivera';
}
