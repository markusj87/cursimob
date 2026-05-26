import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/section_header.dart';
import 'package:cursimob/design/widgets/settings_tile.dart';
import 'package:cursimob/l10n/app_localizations.dart';
import 'package:cursimob/features/settings/presentation/settings_screen_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final packageInfoFuture = PackageInfo.fromPlatform();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spacingLg,
          AppTokens.spacingSm,
          AppTokens.spacingLg,
          AppTokens.spacing3xl,
        ),
        children: [
          if (profile != null) ...[
            SettingsProfileHeader(email: profile.email, accountLabel: l10n.settingsCursimobAccount),
            const SizedBox(height: AppTokens.spacingXl),
          ],
          GroupLabel(l10n.settingsAppearance),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.color_lens_rounded,
                title: l10n.settingsTheme,
                subtitle: _themeLabel(l10n, themeMode),
                onTap: () => _showThemePicker(context, ref, themeMode),
              ),
              SettingsTile(
                icon: Icons.translate_rounded,
                title: l10n.settingsLanguage,
                subtitle: _localeLabel(l10n, locale),
                onTap: () => _showLocalePicker(context, ref, locale),
              ),
            ],
          ),
          GroupLabel(l10n.settingsAccount),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.vpn_key_rounded,
                title: l10n.settingsCursorKey,
                subtitle: l10n.settingsCursorKeySubtitle,
                onTap: () => context.push('/keys'),
              ),
              SettingsTile(
                icon: Icons.insights_rounded,
                title: l10n.settingsUsage,
                subtitle: l10n.settingsUsageSubtitle,
                onTap: () => context.push('/usage'),
              ),
              SettingsTile(
                icon: Icons.delete_forever_rounded,
                title: l10n.settingsDeleteAccount,
                subtitle: l10n.settingsDeleteAccountSubtitle,
                destructive: true,
                onTap: () => _deleteAccount(context, ref),
              ),
            ],
          ),
          GroupLabel(l10n.settingsLegal),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.description_outlined,
                title: l10n.settingsTerms,
                onTap: () => context.push('/legal/terms'),
              ),
              SettingsTile(
                icon: Icons.shield_outlined,
                title: l10n.settingsPrivacy,
                onTap: () => context.push('/legal/privacy'),
              ),
              SettingsTile(
                icon: Icons.open_in_new_rounded,
                title: l10n.settingsThirdParty,
                subtitle: l10n.settingsThirdPartySubtitle,
                onTap: () => launchUrl(
                  Uri.parse('https://cursor.com/terms'),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),
          GroupLabel(l10n.settingsAbout),
          FutureBuilder<PackageInfo>(
            future: packageInfoFuture,
            builder: (context, snapshot) {
              final version = snapshot.data?.version ?? '—';
              return SettingsGroup(
                children: [
                  SettingsTile(
                    icon: Icons.info_outline_rounded,
                    title: l10n.settingsAppVersion,
                    subtitle: version,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppTokens.spacingXl),
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.logout_rounded,
                title: l10n.settingsLogoutTitle,
                subtitle: l10n.settingsLogoutSubtitle,
                destructive: true,
                onTap: () => _logout(context, ref),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.spacingXl),
          FutureBuilder<PackageInfo>(
            future: packageInfoFuture,
            builder: (context, snapshot) {
              final version = snapshot.data?.version ?? '—';
              return Center(
                child: Text(
                  l10n.settingsVersionFooter(l10n.appTitle, version),
                  style: theme.textTheme.bodySmall?.copyWith(color: ext.textMuted),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _themeLabel(AppLocalizations l10n, ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return l10n.settingsThemeSystem;
      case ThemeMode.light:
        return l10n.settingsThemeLight;
      case ThemeMode.dark:
        return l10n.settingsThemeDark;
    }
  }

  String _localeLabel(AppLocalizations l10n, Locale? locale) {
    final code = locale?.languageCode ?? 'en';
    return AppLocalization.labelFor(l10n, code);
  }

  Future<void> _showThemePicker(
    BuildContext context,
    WidgetRef ref,
    ThemeMode current,
  ) async {
    final l10n = context.l10n;
    final selected = await showModalBottomSheet<ThemeMode>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SettingsOptionPickerSheet(
          title: l10n.settingsTheme,
          options: [
            SettingsOptionEntry(
              value: ThemeMode.system,
              label: l10n.settingsThemeSystem,
              icon: Icons.brightness_auto_rounded,
            ),
            SettingsOptionEntry(
              value: ThemeMode.light,
              label: l10n.settingsThemeLight,
              icon: Icons.light_mode_rounded,
            ),
            SettingsOptionEntry(
              value: ThemeMode.dark,
              label: l10n.settingsThemeDark,
              icon: Icons.dark_mode_rounded,
            ),
          ],
          selected: current,
        );
      },
    );
    if (selected != null) {
      await ref.read(themeModeProvider.notifier).set(selected);
    }
  }

  Future<void> _showLocalePicker(
    BuildContext context,
    WidgetRef ref,
    Locale? current,
  ) async {
    final l10n = context.l10n;
    final code = current?.languageCode ?? 'en';
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SettingsOptionPickerSheet<String>(
          title: l10n.settingsLanguage,
          options: [
            for (final localeCode in AppLocalization.supportedLocaleCodes)
              SettingsOptionEntry(
                value: localeCode,
                label: AppLocalization.labelFor(l10n, localeCode),
                icon: Icons.language_rounded,
              ),
          ],
          selected: code,
        );
      },
    );
    if (selected == null || selected == code) {
      return;
    }
    await ref.read(localeProvider.notifier).set(Locale(selected));
    final hasSession = await ref.read(authSessionProvider.future);
    if (hasSession) {
      await ref.read(authRepositoryProvider).patchMe({'locale': selected});
      ref.invalidate(userProfileProvider);
    }
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(authRepositoryProvider).logout();
    ref.invalidate(authSessionProvider);
    ref.invalidate(userProfileProvider);
    if (context.mounted) context.go('/');
  }

  Future<void> _deleteAccount(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final result = await showDialog<DeleteAccountDialogResult>(
      context: context,
      builder: (dialogContext) => SettingsDeleteAccountDialog(l10n: l10n),
    );
    if (result == null || !result.confirmed || !context.mounted) {
      return;
    }

    final deleteResult = await ref
        .read(authRepositoryProvider)
        .deleteAccount(password: result.password);
    if (!context.mounted) return;
    if (deleteResult.isOk) {
      ref.invalidate(authSessionProvider);
      ref.invalidate(userProfileProvider);
      context.go('/login');
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.settingsDeleteAccountFailed)),
    );
  }
}
