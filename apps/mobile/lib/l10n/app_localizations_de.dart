// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'cursimob';

  @override
  String get localeSwitch => 'Sprache';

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
  String get login => 'Anmelden';

  @override
  String get register => 'Registrieren';

  @override
  String get email => 'E-Mail';

  @override
  String get password => 'Passwort';

  @override
  String get cursorKey => 'Cursor-API-Schlüssel';

  @override
  String get cursorKeyHint => 'Cursor-API-Schlüssel einfügen';

  @override
  String cursorKeyMasked(String suffix) {
    return 'Schlüssel endet auf $suffix';
  }

  @override
  String get cursorKeyDelete => 'API-Schlüssel entfernen';

  @override
  String get cursorKeyDeleteConfirmTitle => 'API-Schlüssel entfernen?';

  @override
  String get cursorKeyDeleteConfirmBody =>
      'Dein verschlüsselter Schlüssel wird vom Server gelöscht. Du kannst jederzeit einen neuen hinzufügen.';

  @override
  String get cursorKeyDeleteConfirmAction => 'Entfernen';

  @override
  String get cursorKeyDeleteSuccess => 'API-Schlüssel entfernt';

  @override
  String get cursorKeyDeleteFailed =>
      'API-Schlüssel konnte nicht entfernt werden';

  @override
  String get save => 'Speichern';

  @override
  String get apply => 'Anwenden';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get done => 'Fertig';

  @override
  String get sessions => 'Sitzungen';

  @override
  String get sessionsSubtitle => 'Deine Cursor-Cloud-Agent-Sitzungen';

  @override
  String get newSession => 'Neue Sitzung';

  @override
  String get newSessionShort => 'Neu';

  @override
  String get searchSessions => 'Sitzungen suchen';

  @override
  String get chat => 'Chat';

  @override
  String get send => 'Senden';

  @override
  String get stop => 'Stoppen';

  @override
  String get agentBusy => 'Agent ist beschäftigt';

  @override
  String get onboardingTitle => 'Erste Schritte';

  @override
  String get onboardingStep1 => 'Konto erstellen';

  @override
  String get onboardingStep2 => 'Cursor-API-Schlüssel hinzufügen';

  @override
  String get onboardingStep3 => 'GitHub verbinden';

  @override
  String get onboardingStep4 => 'Repo und Branch wählen';

  @override
  String onboardingStepCount(int current, int total) {
    return 'Schritt $current von $total';
  }

  @override
  String get onboardingNext => 'Weiter';

  @override
  String get onboardingBack => 'Zurück';

  @override
  String get onboardingFinish => 'Abschließen';

  @override
  String get onboardingWelcome => 'Willkommen';

  @override
  String get onboardingWelcomeBody =>
      'In drei schnellen Schritten startest du deine erste Cloud-Sitzung.';

  @override
  String get reconnectGit => 'GitHub erneut verbinden';

  @override
  String get repo => 'Repository';

  @override
  String get branch => 'Branch';

  @override
  String get selectRepo => 'Repository auswählen';

  @override
  String get selectBranch => 'Branch auswählen';

  @override
  String get searchRepos => 'Repositories suchen';

  @override
  String get noRepoMatches => 'Keine Repositories entsprechen deiner Suche';

  @override
  String get searchBranches => 'Branches suchen';

  @override
  String get noBranchMatches => 'Keine Branches entsprechen deiner Suche';

  @override
  String get branchManualHint => 'z. B. main';

  @override
  String get branchName => 'Branch-Name';

  @override
  String get branchesLoadFailed =>
      'Branches konnten nicht automatisch geladen werden. Gib den Branch-Namen unten ein.';

  @override
  String get usage => 'Nutzung';

  @override
  String get usageSubtitle => 'Verbrauchte Tokens und Laufstatistiken';

  @override
  String get budget => 'Budget';

  @override
  String get budgetHint => 'Wir warnen dich, wenn du das Limit erreichst.';

  @override
  String get tokenCeiling => 'Token-Obergrenze';

  @override
  String get plan => 'Plan';

  @override
  String get diff => 'Diff';

  @override
  String get prOpen => 'Pull Request öffnen';

  @override
  String prNumber(int number) {
    return 'PR #$number';
  }

  @override
  String get errors => 'Fehler';

  @override
  String get errorGeneric => 'Etwas ist schiefgelaufen';

  @override
  String get errorNetwork => 'Netzwerkfehler. Prüfe deine Verbindung.';

  @override
  String get connectionErrorBody =>
      'Der cursimob-Server konnte nicht erreicht werden. Stelle sicher, dass die API läuft, und versuche es erneut.';

  @override
  String get errorUnauthorized => 'Bitte erneut anmelden';

  @override
  String get errorValidation => 'Bitte Eingaben prüfen';

  @override
  String get errorAgentNotFound =>
      'Dieser Cursor-Cloud-Agent fehlt. Versuche, die Nachricht erneut zu senden.';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get logout => 'Abmelden';

  @override
  String get welcome => 'Cursor-Agenten von überall ausführen';

  @override
  String get welcomeSubtitle =>
      'Starte Cloud-Sitzungen, prüfe Diffs und veröffentliche PRs vom Handy.';

  @override
  String get loginSubtitle => 'Willkommen zurück.';

  @override
  String get registerSubtitle => 'Erstelle dein cursimob-Konto.';

  @override
  String get loginCta => 'Noch kein Konto?';

  @override
  String get registerCta => 'Bereits ein Konto?';

  @override
  String get noSessions => 'Noch keine Sitzungen';

  @override
  String get noSessionsBody =>
      'Starte eine neue Sitzung, um deinen ersten Prompt an einen Cursor-Cloud-Agenten zu senden.';

  @override
  String get modelPicker => 'Modell';

  @override
  String get searchModels => 'Modelle suchen';

  @override
  String get noModelMatches => 'Keine Modelle passen zur Suche';

  @override
  String get modelAuto => 'Auto';

  @override
  String get modelAutoDescription =>
      'Cursor wählt das beste Modell für den Prompt.';

  @override
  String get modelParameters => 'Parameter';

  @override
  String get statusQueued => 'In Warteschlange';

  @override
  String get statusRunning => 'Läuft';

  @override
  String get statusDone => 'Fertig';

  @override
  String get statusError => 'Fehler';

  @override
  String get statusIdle => 'Leerlauf';

  @override
  String get composerHint => 'Nachricht an deinen Agenten…';

  @override
  String get composerAdd => 'Kontext hinzufügen';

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
  String get chatThinking => 'Denkt nach';

  @override
  String get chatWorking => 'Arbeitet';

  @override
  String get chatThoughtComplete => 'Nachdenken abgeschlossen';

  @override
  String chatThoughtForSeconds(int seconds) {
    return '${seconds}s nachgedacht';
  }

  @override
  String chatActivitySteps(int completed, int total) {
    return '$completed von $total Schritten';
  }

  @override
  String get chatEmptyTitle => 'Frag einfach los';

  @override
  String get chatEmptyBody =>
      'Beschreibe, was der Agent tun soll. Er kann Code lesen, Dateien bearbeiten und PRs öffnen.';

  @override
  String get scrollToBottom => 'Zu den neuesten Nachrichten scrollen';

  @override
  String get tokensIn => 'Tokens rein';

  @override
  String get tokensOut => 'Tokens raus';

  @override
  String get runCount => 'Läufe';

  @override
  String get gitNotConnected => 'GitHub ist nicht verbunden';

  @override
  String get gitConnected => 'GitHub verbunden';

  @override
  String get gitConnectHelp =>
      'GitHub wird auf deinem Cursor-Konto unter cursor.com verknüpft — nicht in dieser App. Cloud-Agenten klonen Repos über diese Integration.';

  @override
  String get gitConnectHint =>
      'Verbinde GitHub in Cursor und tippe dann erneut auf Prüfen.';

  @override
  String get openCursorIntegrations => 'Cursor-Einstellungen öffnen';

  @override
  String get checkGitAgain => 'Erneut prüfen';

  @override
  String get streamDisconnected =>
      'Verbindung verloren. Tippe auf Wiederholen, um fortzufahren.';

  @override
  String get streamReconnecting => 'Verbinde erneut…';

  @override
  String get budgetSaved => 'Budget gespeichert';

  @override
  String usagePeriodDays(int days) {
    return 'Letzte $days Tage';
  }

  @override
  String usagePeriodRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get usageTotalTokens => 'Tokens gesamt';

  @override
  String get usageEstimatedCost => 'Geschätzte Kosten';

  @override
  String get usageNoCostData =>
      'Für diese Läufe liegen noch keine Kostendaten vor.';

  @override
  String usageBudgetProgress(String used, String ceiling) {
    return '$used / $ceiling Tokens';
  }

  @override
  String usageBudgetPercent(int percent) {
    return '$percent % des Tagesbudgets';
  }

  @override
  String get usageBudgetUnset =>
      'Lege eine tägliche Token-Obergrenze fest, um die Nutzung in dieser App zu verfolgen.';

  @override
  String get usageRecentRuns => 'Letzte Läufe';

  @override
  String usageRecentRunsCount(int count) {
    return '$count Läufe in diesem Zeitraum';
  }

  @override
  String get usageLoadMoreRuns => 'Weitere Läufe laden';

  @override
  String get usageNoRuns => 'In diesem Zeitraum noch keine Läufe.';

  @override
  String usageRunTokens(String input, String output) {
    return '$input rein · $output raus';
  }

  @override
  String usageRunCost(String cost) {
    return '$cost';
  }

  @override
  String get cursorPlanManage => 'Plan & On-Demand verwalten';

  @override
  String get cursorPlanManageSubtitle =>
      'Cursor-Einstellungen für Abrechnung und Plannutzung öffnen';

  @override
  String get cursorAccountSection => 'Cursor-Konto';

  @override
  String get keysSettings => 'API-Schlüssel';

  @override
  String get learnMore => 'Mehr erfahren';

  @override
  String get settings => 'Einstellungen';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsAccount => 'Konto';

  @override
  String get settingsPreferences => 'Einstellungen';

  @override
  String get settingsAbout => 'Info';

  @override
  String get settingsTheme => 'Design';

  @override
  String get settingsThemeSystem => 'Systemstandard';

  @override
  String get settingsThemeLight => 'Hell';

  @override
  String get settingsThemeDark => 'Dunkel';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsCursorKey => 'Cursor-API-Schlüssel';

  @override
  String get settingsCursorKeySubtitle => 'Schlüssel für Agenten verwalten';

  @override
  String get settingsUsage => 'Nutzung & Budget';

  @override
  String get settingsUsageSubtitle => 'Verbrauchte Tokens und Budgetkontrollen';

  @override
  String get settingsLogoutTitle => 'Abmelden';

  @override
  String get settingsLogoutSubtitle => 'Auf diesem Gerät abmelden';

  @override
  String get settingsAppVersion => 'App-Version';

  @override
  String get settingsLegal => 'Rechtliches';

  @override
  String get settingsPrivacy => 'Datenschutz';

  @override
  String get settingsTerms => 'Nutzungsbedingungen';

  @override
  String get settingsThirdParty => 'Drittanbieter';

  @override
  String get settingsThirdPartySubtitle =>
      'Cursor führt Agenten unter eigenen Bedingungen und Datenschutzrichtlinien aus';

  @override
  String get settingsDeleteAccount => 'Konto löschen';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Konto und gespeicherte Daten dauerhaft entfernen';

  @override
  String get settingsDeleteAccountConfirmTitle => 'Konto löschen?';

  @override
  String get settingsDeleteAccountConfirmBody =>
      'Dies löscht dauerhaft dein Konto, den verschlüsselten Cursor-Schlüssel, Sitzungen und den Chatverlauf. Das kann nicht rückgängig gemacht werden.';

  @override
  String get settingsDeleteAccountConfirmAction => 'Konto löschen';

  @override
  String get settingsDeleteAccountPasswordHint =>
      'Passwort zur Bestätigung eingeben';

  @override
  String get settingsDeleteAccountFailed =>
      'Konto konnte nicht gelöscht werden. Prüfe dein Passwort und versuche es erneut.';

  @override
  String get registerLegalConsentLead => 'Ich stimme den';

  @override
  String get registerLegalConsentAnd => 'und der';

  @override
  String get registerAcceptRequired =>
      'Bitte Bedingungen akzeptieren, um fortzufahren';

  @override
  String get legalLoadFailed => 'Dieses Dokument konnte nicht geladen werden';

  @override
  String get viewAll => 'Alle anzeigen';

  @override
  String get agentsRecent => 'Zuletzt';

  @override
  String get agentsAll => 'Alle Sitzungen';

  @override
  String get sessionExpired => 'Sitzung abgelaufen. Bitte erneut anmelden.';

  @override
  String get messageCopied => 'Nachricht in die Zwischenablage kopiert';

  @override
  String get settingsCursimobAccount => 'cursimob-Konto';

  @override
  String settingsVersionFooter(String appName, String version) {
    return '$appName · v$version';
  }

  @override
  String get archiveSession => 'Sitzung archivieren';

  @override
  String get archiveSessionTitle => 'Diese Sitzung archivieren?';

  @override
  String get archiveSessionBody =>
      'Die Sitzung wird aus deiner Liste entfernt. Du kannst jederzeit eine neue starten.';

  @override
  String get archiveSessionConfirm => 'Archivieren';
}
