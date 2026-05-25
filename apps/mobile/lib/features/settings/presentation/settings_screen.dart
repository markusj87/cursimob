import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/section_header.dart';
import 'package:cursimob/design/widgets/settings_tile.dart';
import 'package:cursimob/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
            _ProfileHeader(email: profile.email),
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
          SettingsGroup(
            children: [
              SettingsTile(
                icon: Icons.info_outline_rounded,
                title: l10n.settingsAppVersion,
                subtitle: '1.0.0',
              ),
            ],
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
          Center(
            child: Text(
              'cursimob · v1.0.0',
              style: theme.textTheme.bodySmall?.copyWith(color: ext.textMuted),
            ),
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
        return _OptionPickerSheet(
          title: l10n.settingsTheme,
          options: [
            _OptionEntry(
              value: ThemeMode.system,
              label: l10n.settingsThemeSystem,
              icon: Icons.brightness_auto_rounded,
            ),
            _OptionEntry(
              value: ThemeMode.light,
              label: l10n.settingsThemeLight,
              icon: Icons.light_mode_rounded,
            ),
            _OptionEntry(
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
        return _OptionPickerSheet<String>(
          title: l10n.settingsLanguage,
          options: [
            for (final localeCode in AppLocalization.supportedLocaleCodes)
              _OptionEntry(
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
      builder: (dialogContext) => _DeleteAccountDialog(l10n: l10n),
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

class DeleteAccountDialogResult {
  const DeleteAccountDialogResult({
    required this.confirmed,
    required this.password,
  });

  final bool confirmed;
  final String password;
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.l10n});

  final AppLocalizations l10n;

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  void _close({required bool confirmed}) {
    Navigator.of(context).pop(
      DeleteAccountDialogResult(
        confirmed: confirmed,
        password: confirmed ? _passwordController.text : '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(l10n.settingsDeleteAccountConfirmTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.settingsDeleteAccountConfirmBody),
          const SizedBox(height: AppTokens.spacingLg),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: l10n.settingsDeleteAccountPasswordHint,
            ),
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => _close(confirmed: false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () {
            if (_passwordController.text.isEmpty) {
              return;
            }
            _close(confirmed: true);
          },
          child: Text(l10n.settingsDeleteAccountConfirmAction),
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final initials = email.isNotEmpty ? email[0].toUpperCase() : '?';

    return Container(
      padding: const EdgeInsets.all(AppTokens.spacingLg),
      decoration: BoxDecoration(
        color: ext.surfaceElevated,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        border: Border.all(color: ext.border),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: ext.accentSoft,
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Center(
              child: Text(
                initials,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppTokens.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(email, style: theme.textTheme.titleMedium),
                Text(
                  'cursimob account',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ext.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionEntry<T> {
  const _OptionEntry({
    required this.value,
    required this.label,
    required this.icon,
  });

  final T value;
  final String label;
  final IconData icon;
}

class _OptionPickerSheet<T> extends StatelessWidget {
  const _OptionPickerSheet({
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<_OptionEntry<T>> options;
  final T selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spacingLg,
          AppTokens.spacingSm,
          AppTokens.spacingLg,
          AppTokens.spacingLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.spacingMd),
              child: Text(title, style: theme.textTheme.titleMedium),
            ),
            for (final option in options)
              InkWell(
                onTap: () => Navigator.of(context).pop(option.value),
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.spacingSm,
                    vertical: AppTokens.spacingMd,
                  ),
                  child: Row(
                    children: [
                      Icon(option.icon, color: ext.textSecondary, size: 22),
                      const SizedBox(width: AppTokens.spacingMd),
                      Expanded(
                        child: Text(
                          option.label,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                      if (option.value == selected)
                        Icon(
                          Icons.check_rounded,
                          color: theme.colorScheme.primary,
                          size: 22,
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
