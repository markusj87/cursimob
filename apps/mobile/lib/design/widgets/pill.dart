import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';

enum PillTone { neutral, info, success, warning, error }

/// Lightweight inline tag with text + optional icon.
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.icon,
    this.tone = PillTone.neutral,
    this.compact = false,
  });

  final String label;
  final IconData? icon;
  final PillTone tone;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final colors = _toneColors(tone, theme, ext);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppTokens.spacingSm : AppTokens.spacingMd,
        vertical: compact ? 2 : AppTokens.spacingXs,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 10 : 12, color: colors.foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.foreground,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  _PillColors _toneColors(
    PillTone tone,
    ThemeData theme,
    AppThemeExtension ext,
  ) {
    final scheme = theme.colorScheme;
    switch (tone) {
      case PillTone.neutral:
        return _PillColors(
          background: ext.surfaceHigh,
          border: ext.border,
          foreground: ext.textSecondary,
        );
      case PillTone.info:
        return _PillColors(
          background: ext.accentSoft,
          border: scheme.primary.withValues(alpha: 0.25),
          foreground: scheme.primary,
        );
      case PillTone.success:
        return _PillColors(
          background: ext.successSoft,
          border: ext.success.withValues(alpha: 0.4),
          foreground: ext.success,
        );
      case PillTone.warning:
        return _PillColors(
          background: ext.warningSoft,
          border: ext.warning.withValues(alpha: 0.4),
          foreground: ext.warning,
        );
      case PillTone.error:
        return _PillColors(
          background: ext.errorSoft,
          border: scheme.error.withValues(alpha: 0.4),
          foreground: scheme.error,
        );
    }
  }
}

class _PillColors {
  const _PillColors({
    required this.background,
    required this.border,
    required this.foreground,
  });

  final Color background;
  final Color border;
  final Color foreground;
}
