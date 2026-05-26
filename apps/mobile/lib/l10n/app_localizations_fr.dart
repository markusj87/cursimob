// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'cursimob';

  @override
  String get localeSwitch => 'Langue';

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
  String get login => 'Se connecter';

  @override
  String get register => 'S\'inscrire';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get cursorKey => 'Clé API Cursor';

  @override
  String get cursorKeyHint => 'Collez votre clé API Cursor';

  @override
  String cursorKeyMasked(String suffix) {
    return 'Clé se terminant par $suffix';
  }

  @override
  String get cursorKeyDelete => 'Supprimer la clé API';

  @override
  String get cursorKeyDeleteConfirmTitle => 'Supprimer la clé API ?';

  @override
  String get cursorKeyDeleteConfirmBody =>
      'Votre clé chiffrée sera supprimée du serveur. Vous pourrez en ajouter une nouvelle à tout moment.';

  @override
  String get cursorKeyDeleteConfirmAction => 'Supprimer';

  @override
  String get cursorKeyDeleteSuccess => 'Clé API supprimée';

  @override
  String get cursorKeyDeleteFailed => 'Impossible de supprimer la clé API';

  @override
  String get save => 'Enregistrer';

  @override
  String get apply => 'Appliquer';

  @override
  String get cancel => 'Annuler';

  @override
  String get done => 'Terminé';

  @override
  String get sessions => 'Sessions';

  @override
  String get sessionsSubtitle => 'Vos sessions d\'agents cloud Cursor';

  @override
  String get newSession => 'Nouvelle session';

  @override
  String get newSessionShort => 'Nouvelle';

  @override
  String get searchSessions => 'Rechercher des sessions';

  @override
  String get chat => 'Chat';

  @override
  String get send => 'Envoyer';

  @override
  String get stop => 'Arrêter';

  @override
  String get agentBusy => 'L\'agent est occupé';

  @override
  String get onboardingTitle => 'Premiers pas';

  @override
  String get onboardingStep1 => 'Créez votre compte';

  @override
  String get onboardingStep2 => 'Ajoutez votre clé API Cursor';

  @override
  String get onboardingStep3 => 'Connectez GitHub';

  @override
  String get onboardingStep4 => 'Choisissez un dépôt et une branche';

  @override
  String onboardingStepCount(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get onboardingNext => 'Continuer';

  @override
  String get onboardingBack => 'Retour';

  @override
  String get onboardingFinish => 'Terminer';

  @override
  String get onboardingWelcome => 'Bienvenue';

  @override
  String get onboardingWelcomeBody =>
      'Nous vous guiderons en trois étapes rapides pour lancer votre première session cloud.';

  @override
  String get reconnectGit => 'Reconnecter GitHub';

  @override
  String get repo => 'Dépôt';

  @override
  String get branch => 'Branche';

  @override
  String get selectRepo => 'Sélectionner un dépôt';

  @override
  String get selectBranch => 'Sélectionner une branche';

  @override
  String get searchRepos => 'Rechercher des dépôts';

  @override
  String get noRepoMatches => 'Aucun dépôt ne correspond à votre recherche';

  @override
  String get searchBranches => 'Rechercher des branches';

  @override
  String get noBranchMatches =>
      'Aucune branche ne correspond à votre recherche';

  @override
  String get branchManualHint => 'p. ex. main';

  @override
  String get branchName => 'Nom de la branche';

  @override
  String get branchesLoadFailed =>
      'Impossible de charger les branches automatiquement. Saisissez le nom de la branche ci-dessous.';

  @override
  String get usage => 'Utilisation';

  @override
  String get usageSubtitle => 'Tokens consommés et statistiques d\'exécution';

  @override
  String get budget => 'Budget';

  @override
  String get budgetHint =>
      'Nous vous avertirons lorsque vous atteindrez la limite.';

  @override
  String get tokenCeiling => 'Plafond de tokens';

  @override
  String get plan => 'Plan';

  @override
  String get diff => 'Diff';

  @override
  String get prOpen => 'Ouvrir la pull request';

  @override
  String prNumber(int number) {
    return 'PR #$number';
  }

  @override
  String get errors => 'Erreurs';

  @override
  String get errorGeneric => 'Une erreur s\'est produite';

  @override
  String get errorNetwork => 'Erreur réseau. Vérifiez votre connexion.';

  @override
  String get connectionErrorBody =>
      'Impossible de joindre le serveur cursimob. Assurez-vous que l\'API est en cours d\'exécution et réessayez.';

  @override
  String get errorUnauthorized => 'Veuillez vous reconnecter';

  @override
  String get errorValidation => 'Vérifiez vos informations';

  @override
  String get errorAgentNotFound =>
      'Cet agent cloud Cursor est introuvable. Réessayez d\'envoyer votre message.';

  @override
  String get retry => 'Réessayer';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get welcome => 'Exécutez des agents Cursor partout';

  @override
  String get welcomeSubtitle =>
      'Lancez des sessions cloud, examinez les diffs et publiez des PR depuis votre téléphone.';

  @override
  String get loginSubtitle => 'Bon retour.';

  @override
  String get registerSubtitle => 'Créez votre compte cursimob.';

  @override
  String get loginCta => 'Pas encore de compte ?';

  @override
  String get registerCta => 'Vous avez déjà un compte ?';

  @override
  String get noSessions => 'Aucune session pour l\'instant';

  @override
  String get noSessionsBody =>
      'Démarrez une nouvelle session pour envoyer votre premier prompt à un agent cloud Cursor.';

  @override
  String get modelPicker => 'Modèle';

  @override
  String get searchModels => 'Rechercher des modèles';

  @override
  String get noModelMatches => 'Aucun modèle ne correspond à la recherche';

  @override
  String get modelAuto => 'Auto';

  @override
  String get modelAutoDescription =>
      'Laissez Cursor choisir le meilleur modèle pour le prompt.';

  @override
  String get modelParameters => 'Paramètres';

  @override
  String get statusQueued => 'En file d\'attente';

  @override
  String get statusRunning => 'En cours';

  @override
  String get statusDone => 'Terminé';

  @override
  String get statusError => 'Erreur';

  @override
  String get statusIdle => 'Inactif';

  @override
  String get composerHint => 'Écrivez à votre agent…';

  @override
  String get composerAdd => 'Ajouter du contexte';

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
  String get chatThinking => 'Réflexion';

  @override
  String get chatWorking => 'Travail en cours';

  @override
  String get chatThoughtComplete => 'Réflexion terminée';

  @override
  String chatThoughtForSeconds(int seconds) {
    return 'A réfléchi pendant ${seconds}s';
  }

  @override
  String chatActivitySteps(int completed, int total) {
    return '$completed sur $total étapes';
  }

  @override
  String get chatEmptyTitle => 'Demandez n\'importe quoi';

  @override
  String get chatEmptyBody =>
      'Décrivez ce que vous voulez que l\'agent fasse. Il peut lire le code, modifier des fichiers et ouvrir des PR.';

  @override
  String get scrollToBottom => 'Aller aux messages les plus récents';

  @override
  String get tokensIn => 'Tokens entrée';

  @override
  String get tokensOut => 'Tokens sortie';

  @override
  String get runCount => 'Exécutions';

  @override
  String get gitNotConnected => 'GitHub n\'est pas connecté';

  @override
  String get gitConnected => 'GitHub connecté';

  @override
  String get gitConnectHelp =>
      'GitHub est lié sur votre compte Cursor sur cursor.com — pas dans cette app. Les agents cloud clonent les dépôts via cette intégration.';

  @override
  String get gitConnectHint =>
      'Connectez GitHub dans Cursor, puis appuyez sur Vérifier à nouveau.';

  @override
  String get openCursorIntegrations => 'Ouvrir les paramètres Cursor';

  @override
  String get checkGitAgain => 'Vérifier à nouveau';

  @override
  String get streamDisconnected =>
      'Connexion perdue. Appuyez sur réessayer pour reprendre.';

  @override
  String get streamReconnecting => 'Reconnexion…';

  @override
  String get budgetSaved => 'Budget enregistré';

  @override
  String usagePeriodDays(int days) {
    return '$days derniers jours';
  }

  @override
  String usagePeriodRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get usageTotalTokens => 'Total de tokens';

  @override
  String get usageEstimatedCost => 'Coût estimé';

  @override
  String get usageNoCostData =>
      'Les données de coût ne sont pas encore disponibles pour ces exécutions.';

  @override
  String usageBudgetProgress(String used, String ceiling) {
    return '$used / $ceiling tokens';
  }

  @override
  String usageBudgetPercent(int percent) {
    return '$percent % du budget quotidien';
  }

  @override
  String get usageBudgetUnset =>
      'Définissez un plafond quotidien de tokens pour suivre l\'utilisation dans cette app.';

  @override
  String get usageRecentRuns => 'Exécutions récentes';

  @override
  String usageRecentRunsCount(int count) {
    return '$count exécutions sur cette période';
  }

  @override
  String get usageLoadMoreRuns => 'Charger plus d\'exécutions';

  @override
  String get usageNoRuns =>
      'Aucune exécution sur cette période pour l\'instant.';

  @override
  String usageRunTokens(String input, String output) {
    return '$input entr · $output sort';
  }

  @override
  String usageRunCost(String cost) {
    return '$cost';
  }

  @override
  String get cursorPlanManage => 'Gérer le plan et l\'usage à la demande';

  @override
  String get cursorPlanManageSubtitle =>
      'Ouvrir les paramètres Cursor pour la facturation et l\'usage du plan';

  @override
  String get cursorAccountSection => 'Compte Cursor';

  @override
  String get keysSettings => 'Clé API';

  @override
  String get learnMore => 'En savoir plus';

  @override
  String get settings => 'Paramètres';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsAccount => 'Compte';

  @override
  String get settingsPreferences => 'Préférences';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsThemeSystem => 'Comme le système';

  @override
  String get settingsThemeLight => 'Clair';

  @override
  String get settingsThemeDark => 'Sombre';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsCursorKey => 'Clé API Cursor';

  @override
  String get settingsCursorKeySubtitle =>
      'Gérer la clé utilisée pour exécuter les agents';

  @override
  String get settingsUsage => 'Utilisation et budget';

  @override
  String get settingsUsageSubtitle => 'Tokens consommés et contrôles de budget';

  @override
  String get settingsLogoutTitle => 'Se déconnecter';

  @override
  String get settingsLogoutSubtitle => 'Se déconnecter de cet appareil';

  @override
  String get settingsAppVersion => 'Version de l\'app';

  @override
  String get settingsLegal => 'Mentions légales';

  @override
  String get settingsPrivacy => 'Politique de confidentialité';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get settingsThirdParty => 'Services tiers';

  @override
  String get settingsThirdPartySubtitle =>
      'Cursor exécute les agents selon ses propres conditions et politique de confidentialité';

  @override
  String get settingsDeleteAccount => 'Supprimer le compte';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Supprimer définitivement votre compte et vos données stockées';

  @override
  String get settingsDeleteAccountConfirmTitle => 'Supprimer votre compte ?';

  @override
  String get settingsDeleteAccountConfirmBody =>
      'Cela supprime définitivement votre compte, la clé Cursor chiffrée, les sessions et l\'historique de chat. Cette action est irréversible.';

  @override
  String get settingsDeleteAccountConfirmAction => 'Supprimer le compte';

  @override
  String get settingsDeleteAccountPasswordHint =>
      'Entrez votre mot de passe pour confirmer';

  @override
  String get settingsDeleteAccountFailed =>
      'Impossible de supprimer le compte. Vérifiez votre mot de passe et réessayez.';

  @override
  String get registerLegalConsentLead => 'J\'accepte les';

  @override
  String get registerLegalConsentAnd => 'et la';

  @override
  String get registerAcceptRequired => 'Acceptez les conditions pour continuer';

  @override
  String get legalLoadFailed => 'Impossible de charger ce document';

  @override
  String get viewAll => 'Tout afficher';

  @override
  String get agentsRecent => 'Récentes';

  @override
  String get agentsAll => 'Toutes les sessions';

  @override
  String get sessionExpired => 'Session expirée. Veuillez vous reconnecter.';

  @override
  String get messageCopied => 'Message copié dans le presse-papiers';

  @override
  String get settingsCursimobAccount => 'compte cursimob';

  @override
  String settingsVersionFooter(String appName, String version) {
    return '$appName · v$version';
  }

  @override
  String get archiveSession => 'Archiver la session';

  @override
  String get archiveSessionTitle => 'Archiver cette session ?';

  @override
  String get archiveSessionBody =>
      'Elle sera retirée de votre liste. Vous pourrez en démarrer une nouvelle à tout moment.';

  @override
  String get archiveSessionConfirm => 'Archiver';
}
