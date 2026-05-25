import 'package:cursimob/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Localization delegates and supported locales.
abstract final class AppLocalization {
  static const supportedLocaleCodes = ['en', 'sv', 'es', 'fr', 'de'];

  static const supportedLocales = [
    Locale('en'),
    Locale('sv'),
    Locale('es'),
    Locale('fr'),
    Locale('de'),
  ];

  static const localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static bool isSupported(String code) =>
      supportedLocaleCodes.contains(code);

  static String labelFor(AppLocalizations l10n, String code) {
    switch (code) {
      case 'sv':
        return l10n.localeSwedish;
      case 'es':
        return l10n.localeSpanish;
      case 'fr':
        return l10n.localeFrench;
      case 'de':
        return l10n.localeGerman;
      default:
        return l10n.localeEnglish;
    }
  }
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
