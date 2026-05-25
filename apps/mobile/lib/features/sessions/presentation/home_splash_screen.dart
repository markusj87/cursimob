import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/app_background.dart';
import 'package:cursimob/design/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Splash home with the brand mark and entry actions for new visitors.
class HomeSplashScreen extends ConsumerWidget {
  const HomeSplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spacingXl,
              AppTokens.spacingLg,
              AppTokens.spacingXl,
              AppTokens.spacingXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: BrandWordmark(size: 32),
                ),
                const Spacer(flex: 2),
                const Center(child: BrandMark(size: 96)),
                const SizedBox(height: AppTokens.spacing3xl),
                Text(
                  l10n.welcome,
                  style: theme.textTheme.displayLarge?.copyWith(
                    fontSize: 32,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTokens.spacingMd),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spacingMd,
                  ),
                  child: Text(
                    l10n.welcomeSubtitle,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: ext.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const Spacer(flex: 3),
                ElevatedButton(
                  onPressed: () => context.push('/register'),
                  child: Text(l10n.register),
                ),
                const SizedBox(height: AppTokens.spacingSm),
                OutlinedButton(
                  onPressed: () => context.push('/login'),
                  child: Text(l10n.login),
                ),
                const SizedBox(height: AppTokens.spacingLg),
                Center(
                  child: Text(
                    'cursimob',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: ext.textMuted,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
