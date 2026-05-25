import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/app/router.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/features/auth/domain/auth_models.dart';
import 'package:cursimob/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CursimobApp extends ConsumerWidget {
  const CursimobApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // When the user profile loads from backend, only hydrate local preferences
    // if the user hasn't explicitly chosen something locally yet.
    ref.listen<AsyncValue<UserProfile?>>(userProfileProvider, (_, next) {
      next.whenData((profile) async {
        if (profile == null) return;
        final localeCode = profile.locale;
        final currentLocale = ref.read(localeProvider);
        if (currentLocale == null &&
            (localeCode == 'en' || localeCode == 'sv')) {
          await ref.read(localeProvider.notifier).set(Locale(localeCode));
        }
      });
    });

    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'cursimob',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: AppLocalization.supportedLocales,
      localizationsDelegates: AppLocalization.localizationsDelegates,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: router,
    );
  }
}
