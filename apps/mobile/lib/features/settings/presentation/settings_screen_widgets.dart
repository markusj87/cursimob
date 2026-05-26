import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class DeleteAccountDialogResult {
  const DeleteAccountDialogResult({
    required this.confirmed,
    required this.password,
  });

  final bool confirmed;
  final String password;
}

class SettingsDeleteAccountDialog extends StatefulWidget {
  const SettingsDeleteAccountDialog({super.key, required this.l10n});

  final AppLocalizations l10n;

  @override
  State<SettingsDeleteAccountDialog> createState() =>
      _SettingsDeleteAccountDialogState();
}

class _SettingsDeleteAccountDialogState
    extends State<SettingsDeleteAccountDialog> {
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

class SettingsProfileHeader extends StatelessWidget {
  const SettingsProfileHeader({
    super.key,
    required this.email,
    required this.accountLabel,
  });

  final String email;
  final String accountLabel;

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
                  accountLabel,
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

class SettingsOptionEntry<T> {
  const SettingsOptionEntry({
    required this.value,
    required this.label,
    required this.icon,
  });

  final T value;
  final String label;
  final IconData icon;
}

class SettingsOptionPickerSheet<T> extends StatelessWidget {
  const SettingsOptionPickerSheet({
    super.key,
    required this.title,
    required this.options,
    required this.selected,
  });

  final String title;
  final List<SettingsOptionEntry<T>> options;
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
