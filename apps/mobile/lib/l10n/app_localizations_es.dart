// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'cursimob';

  @override
  String get localeSwitch => 'Idioma';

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
  String get login => 'Iniciar sesión';

  @override
  String get register => 'Registrarse';

  @override
  String get email => 'Correo electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String get cursorKey => 'Clave API de Cursor';

  @override
  String get cursorKeyHint => 'Pega tu clave API de Cursor';

  @override
  String cursorKeyMasked(String suffix) {
    return 'Clave que termina en $suffix';
  }

  @override
  String get cursorKeyDelete => 'Eliminar clave API';

  @override
  String get cursorKeyDeleteConfirmTitle => '¿Eliminar clave API?';

  @override
  String get cursorKeyDeleteConfirmBody =>
      'Tu clave cifrada se eliminará del servidor. Puedes añadir una nueva en cualquier momento.';

  @override
  String get cursorKeyDeleteConfirmAction => 'Eliminar';

  @override
  String get cursorKeyDeleteSuccess => 'Clave API eliminada';

  @override
  String get cursorKeyDeleteFailed => 'No se pudo eliminar la clave API';

  @override
  String get save => 'Guardar';

  @override
  String get apply => 'Aplicar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get done => 'Listo';

  @override
  String get sessions => 'Sesiones';

  @override
  String get sessionsSubtitle => 'Tus sesiones de agentes en la nube de Cursor';

  @override
  String get newSession => 'Nueva sesión';

  @override
  String get newSessionShort => 'Nueva';

  @override
  String get searchSessions => 'Buscar sesiones';

  @override
  String get chat => 'Chat';

  @override
  String get send => 'Enviar';

  @override
  String get stop => 'Detener';

  @override
  String get agentBusy => 'El agente está ocupado';

  @override
  String get onboardingTitle => 'Primeros pasos';

  @override
  String get onboardingStep1 => 'Crea tu cuenta';

  @override
  String get onboardingStep2 => 'Añade tu clave API de Cursor';

  @override
  String get onboardingStep3 => 'Conecta GitHub';

  @override
  String get onboardingStep4 => 'Elige un repo y una rama';

  @override
  String onboardingStepCount(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get onboardingNext => 'Continuar';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingFinish => 'Finalizar';

  @override
  String get onboardingWelcome => 'Bienvenido';

  @override
  String get onboardingWelcomeBody =>
      'Te guiaremos en tres pasos rápidos para iniciar tu primera sesión en la nube.';

  @override
  String get reconnectGit => 'Reconectar GitHub';

  @override
  String get repo => 'Repositorio';

  @override
  String get branch => 'Rama';

  @override
  String get selectRepo => 'Seleccionar repositorio';

  @override
  String get selectBranch => 'Seleccionar rama';

  @override
  String get searchRepos => 'Buscar repositorios';

  @override
  String get noRepoMatches => 'Ningún repositorio coincide con tu búsqueda';

  @override
  String get searchBranches => 'Buscar ramas';

  @override
  String get noBranchMatches => 'Ninguna rama coincide con tu búsqueda';

  @override
  String get branchManualHint => 'p. ej. main';

  @override
  String get branchName => 'Nombre de la rama';

  @override
  String get branchesLoadFailed =>
      'No se pudieron cargar las ramas automáticamente. Escribe el nombre de la rama abajo.';

  @override
  String get usage => 'Uso';

  @override
  String get usageSubtitle => 'Tokens consumidos y estadísticas de ejecución';

  @override
  String get budget => 'Presupuesto';

  @override
  String get budgetHint => 'Te avisaremos cuando alcances el límite.';

  @override
  String get tokenCeiling => 'Límite de tokens';

  @override
  String get plan => 'Plan';

  @override
  String get diff => 'Diff';

  @override
  String get prOpen => 'Abrir pull request';

  @override
  String prNumber(int number) {
    return 'PR #$number';
  }

  @override
  String get errors => 'Errores';

  @override
  String get errorGeneric => 'Algo salió mal';

  @override
  String get errorNetwork => 'Error de red. Comprueba tu conexión.';

  @override
  String get connectionErrorBody =>
      'No se pudo conectar con el servidor de cursimob. Asegúrate de que la API esté en ejecución e inténtalo de nuevo.';

  @override
  String get errorUnauthorized => 'Inicia sesión de nuevo';

  @override
  String get errorValidation => 'Comprueba tus datos';

  @override
  String get errorAgentNotFound =>
      'Falta este agente en la nube de Cursor. Intenta enviar el mensaje de nuevo.';

  @override
  String get retry => 'Reintentar';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get welcome => 'Ejecuta agentes de Cursor desde cualquier lugar';

  @override
  String get welcomeSubtitle =>
      'Inicia sesiones en la nube, revisa diffs y publica PRs desde tu móvil.';

  @override
  String get loginSubtitle => 'Bienvenido de nuevo.';

  @override
  String get registerSubtitle => 'Crea tu cuenta de cursimob.';

  @override
  String get loginCta => '¿No tienes cuenta?';

  @override
  String get registerCta => '¿Ya tienes cuenta?';

  @override
  String get noSessions => 'Aún no hay sesiones';

  @override
  String get noSessionsBody =>
      'Inicia una nueva sesión para enviar tu primer prompt a un agente en la nube de Cursor.';

  @override
  String get modelPicker => 'Modelo';

  @override
  String get searchModels => 'Buscar modelos';

  @override
  String get noModelMatches => 'Ningún modelo coincide con la búsqueda';

  @override
  String get modelAuto => 'Auto';

  @override
  String get modelAutoDescription =>
      'Deja que Cursor elija el mejor modelo para el prompt.';

  @override
  String get modelParameters => 'Parámetros';

  @override
  String get statusQueued => 'En cola';

  @override
  String get statusRunning => 'En ejecución';

  @override
  String get statusDone => 'Completado';

  @override
  String get statusError => 'Error';

  @override
  String get statusIdle => 'Inactivo';

  @override
  String get composerHint => 'Escribe a tu agente…';

  @override
  String get composerAdd => 'Añadir contexto';

  @override
  String get composerModeAgent => 'Agent';

  @override
  String get composerModePlan => 'Plan';

  @override
  String get composerModeAsk => 'Ask';

  @override
  String get composerModeDebug => 'Debug';

  @override
  String get composerAttachImage => 'Imagen';

  @override
  String get composerSkillsTitle => 'Skills';

  @override
  String get chatThinking => 'Pensando';

  @override
  String get chatWorking => 'Trabajando';

  @override
  String get chatThoughtComplete => 'Pensamiento completado';

  @override
  String chatThoughtForSeconds(int seconds) {
    return 'Pensó durante ${seconds}s';
  }

  @override
  String chatActivitySteps(int completed, int total) {
    return '$completed de $total pasos';
  }

  @override
  String get chatEmptyTitle => 'Pregunta lo que quieras';

  @override
  String get chatEmptyBody =>
      'Describe lo que quieres que haga el agente. Puede leer código, editar archivos y abrir PRs.';

  @override
  String get scrollToBottom => 'Ir a los mensajes más recientes';

  @override
  String get tokensIn => 'Tokens de entrada';

  @override
  String get tokensOut => 'Tokens de salida';

  @override
  String get runCount => 'Ejecuciones';

  @override
  String get gitNotConnected => 'GitHub no está conectado';

  @override
  String get gitConnected => 'GitHub conectado';

  @override
  String get gitConnectHelp =>
      'GitHub se vincula en tu cuenta de Cursor en cursor.com — no dentro de esta app. Los agentes en la nube clonan repos mediante esa integración.';

  @override
  String get gitConnectHint =>
      'Conecta GitHub en Cursor y luego pulsa Comprobar de nuevo.';

  @override
  String get openCursorIntegrations => 'Abrir ajustes de Cursor';

  @override
  String get checkGitAgain => 'Comprobar de nuevo';

  @override
  String get streamDisconnected =>
      'Conexión perdida. Pulsa reintentar para continuar.';

  @override
  String get streamReconnecting => 'Reconectando…';

  @override
  String get budgetSaved => 'Presupuesto guardado';

  @override
  String usagePeriodDays(int days) {
    return 'Últimos $days días';
  }

  @override
  String usagePeriodRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get usageTotalTokens => 'Total de tokens';

  @override
  String get usageEstimatedCost => 'Coste estimado';

  @override
  String get usageNoCostData =>
      'Aún no hay datos de coste para estas ejecuciones.';

  @override
  String usageBudgetProgress(String used, String ceiling) {
    return '$used / $ceiling tokens';
  }

  @override
  String usageBudgetPercent(int percent) {
    return '$percent% del presupuesto diario';
  }

  @override
  String get usageBudgetUnset =>
      'Establece un límite diario de tokens para hacer seguimiento en esta app.';

  @override
  String get usageRecentRuns => 'Ejecuciones recientes';

  @override
  String usageRecentRunsCount(int count) {
    return '$count ejecuciones en este periodo';
  }

  @override
  String get usageLoadMoreRuns => 'Cargar más ejecuciones';

  @override
  String get usageNoRuns => 'Aún no hay ejecuciones en este periodo.';

  @override
  String usageRunTokens(String input, String output) {
    return '$input ent · $output sal';
  }

  @override
  String usageRunCost(String cost) {
    return '$cost';
  }

  @override
  String get cursorPlanManage => 'Gestionar plan y uso bajo demanda';

  @override
  String get cursorPlanManageSubtitle =>
      'Abre los ajustes de Cursor para facturación y uso del plan';

  @override
  String get cursorAccountSection => 'Cuenta de Cursor';

  @override
  String get keysSettings => 'Clave API';

  @override
  String get learnMore => 'Más información';

  @override
  String get settings => 'Ajustes';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get settingsAccount => 'Cuenta';

  @override
  String get settingsPreferences => 'Preferencias';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Como el sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsCursorKey => 'Clave API de Cursor';

  @override
  String get settingsCursorKeySubtitle =>
      'Gestiona la clave usada para ejecutar agentes';

  @override
  String get settingsUsage => 'Uso y presupuesto';

  @override
  String get settingsUsageSubtitle =>
      'Tokens consumidos y controles de presupuesto';

  @override
  String get settingsLogoutTitle => 'Cerrar sesión';

  @override
  String get settingsLogoutSubtitle => 'Salir de este dispositivo';

  @override
  String get settingsAppVersion => 'Versión de la app';

  @override
  String get settingsLegal => 'Legal';

  @override
  String get settingsPrivacy => 'Política de privacidad';

  @override
  String get settingsTerms => 'Términos del servicio';

  @override
  String get settingsThirdParty => 'Servicios de terceros';

  @override
  String get settingsThirdPartySubtitle =>
      'Cursor ejecuta agentes bajo sus propios términos y política de privacidad';

  @override
  String get settingsDeleteAccount => 'Eliminar cuenta';

  @override
  String get settingsDeleteAccountSubtitle =>
      'Eliminar permanentemente tu cuenta y datos almacenados';

  @override
  String get settingsDeleteAccountConfirmTitle => '¿Eliminar tu cuenta?';

  @override
  String get settingsDeleteAccountConfirmBody =>
      'Esto elimina permanentemente tu cuenta, la clave de Cursor cifrada, las sesiones y el historial de chat. No se puede deshacer.';

  @override
  String get settingsDeleteAccountConfirmAction => 'Eliminar cuenta';

  @override
  String get settingsDeleteAccountPasswordHint =>
      'Introduce tu contraseña para confirmar';

  @override
  String get settingsDeleteAccountFailed =>
      'No se pudo eliminar la cuenta. Comprueba tu contraseña e inténtalo de nuevo.';

  @override
  String get registerLegalConsentLead => 'Acepto los';

  @override
  String get registerLegalConsentAnd => 'y la';

  @override
  String get registerAcceptRequired => 'Acepta los términos para continuar';

  @override
  String get legalLoadFailed => 'No se pudo cargar este documento';

  @override
  String get viewAll => 'Ver todo';

  @override
  String get agentsRecent => 'Recientes';

  @override
  String get agentsAll => 'Todas las sesiones';

  @override
  String get sessionExpired =>
      'La sesión ha caducado. Vuelve a iniciar sesión.';

  @override
  String get messageCopied => 'Mensaje copiado al portapapeles';

  @override
  String get settingsCursimobAccount => 'cuenta de cursimob';

  @override
  String settingsVersionFooter(String appName, String version) {
    return '$appName · v$version';
  }

  @override
  String get archiveSession => 'Archivar sesión';

  @override
  String get archiveSessionTitle => '¿Archivar esta sesión?';

  @override
  String get archiveSessionBody =>
      'Esto la elimina de tu lista. Puedes iniciar una nueva cuando quieras.';

  @override
  String get archiveSessionConfirm => 'Archivar';
}
