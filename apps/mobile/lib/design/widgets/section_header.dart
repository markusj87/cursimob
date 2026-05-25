import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';

/// A consistent section header with a short eyebrow label, large title and
/// optional description / trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    this.eyebrow,
    required this.title,
    this.description,
    this.trailing,
  });

  final String? eyebrow;
  final String title;
  final String? description;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                Text(
                  eyebrow!.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: AppTokens.spacingXs),
              ],
              Text(title, style: theme.textTheme.headlineSmall),
              if (description != null) ...[
                const SizedBox(height: AppTokens.spacingXs),
                Text(
                  description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: ext.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppTokens.spacingMd),
          trailing!,
        ],
      ],
    );
  }
}

/// Small label used between list groups inside settings-style layouts.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ext = AppThemeExtension.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.spacingMd,
        AppTokens.spacingLg,
        AppTokens.spacingMd,
        AppTokens.spacingSm,
      ),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: ext.textMuted,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
