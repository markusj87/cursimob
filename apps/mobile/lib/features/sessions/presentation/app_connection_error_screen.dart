import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/app_background.dart';
import 'package:cursimob/design/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shown when the user is signed in but profile/API calls fail.
class AppConnectionErrorScreen extends ConsumerWidget {
  const AppConnectionErrorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final profileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.spacingXl),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: BrandWordmark(),
                ),
                const Spacer(),
                Icon(
                  Icons.cloud_off_rounded,
                  size: 48,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(height: AppTokens.spacingLg),
                Text(
                  l10n.errorNetwork,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTokens.spacingMd),
                Text(
                  l10n.connectionErrorBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: profileAsync.isLoading
                      ? null
                      : () => ref.invalidate(userProfileProvider),
                  child: profileAsync.isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.retry),
                ),
                const SizedBox(height: AppTokens.spacingSm),
                TextButton(
                  onPressed: () async {
                    await ref.read(authRepositoryProvider).logout();
                    ref.invalidate(authSessionProvider);
                    ref.invalidate(userProfileProvider);
                  },
                  child: Text(l10n.settingsLogoutTitle),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
