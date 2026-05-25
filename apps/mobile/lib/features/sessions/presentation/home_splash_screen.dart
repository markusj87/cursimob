import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Splash home with locale switch and entry actions.
class HomeSplashScreen extends ConsumerWidget {
  const HomeSplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spacingXl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: _LocaleSwitch(
                  label: l10n.localeSwitch,
                  locale: locale,
                  onChanged: (next) =>
                      ref.read(localeProvider.notifier).state = next,
                ),
              ),
              const Spacer(),
              Text(
                l10n.welcome,
                style: theme.textTheme.displayLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTokens.spacingMd),
              Text(
                l10n.welcomeSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () => context.push('/login'),
                child: Text(l10n.login),
              ),
              const SizedBox(height: AppTokens.spacingSm),
              OutlinedButton(
                onPressed: () => context.push('/register'),
                child: Text(l10n.register),
              ),
              const SizedBox(height: AppTokens.spacingXl),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocaleSwitch extends StatelessWidget {
  const _LocaleSwitch({
    required this.label,
    required this.locale,
    required this.onChanged,
  });

  final String label;
  final Locale? locale;
  final ValueChanged<Locale> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final current = locale?.languageCode ?? 'en';

    return PopupMenuButton<String>(
      tooltip: label,
      onSelected: (code) => onChanged(Locale(code)),
      itemBuilder: (context) => [
        PopupMenuItem(value: 'en', child: Text(l10n.localeEnglish)),
        PopupMenuItem(value: 'sv', child: Text(l10n.localeSwedish)),
      ],
      child: Chip(
        avatar: const Icon(Icons.language, size: 18),
        label: Text(current == 'sv' ? l10n.localeSwedish : l10n.localeEnglish),
      ),
    );
  }
}
