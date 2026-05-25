import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/app_background.dart';
import 'package:cursimob/design/widgets/brand_mark.dart';
import 'package:flutter/material.dart';

/// Shared layout for auth + splash screens with a glow background, brand mark
/// and a frosted card that hosts the form content.
class AuthShell extends StatelessWidget {
  const AuthShell({
    super.key,
    this.title,
    this.subtitle,
    this.showBrand = true,
    this.appBar,
    this.actions,
    required this.child,
  });

  final String? title;
  final String? subtitle;
  final bool showBrand;
  final PreferredSizeWidget? appBar;

  /// Optional widgets rendered at the bottom of the card (e.g. secondary CTA).
  final List<Widget>? actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    return Scaffold(
      extendBodyBehindAppBar: appBar != null,
      appBar: appBar,
      body: AppBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.spacingXl,
                  AppTokens.spacingLg,
                  AppTokens.spacingXl,
                  AppTokens.spacingXl,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - AppTokens.spacingXxl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (showBrand) ...[
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: BrandWordmark(),
                        ),
                        const SizedBox(height: AppTokens.spacingXxl),
                      ],
                      if (title != null) ...[
                        Text(
                          title!,
                          style: theme.textTheme.displayMedium,
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: AppTokens.spacingSm),
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: ext.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppTokens.spacingXl),
                      ],
                      _GlassCard(child: child),
                      if (actions != null) ...[
                        const SizedBox(height: AppTokens.spacingLg),
                        ...actions!,
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ext = AppThemeExtension.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: ext.surfaceElevated.withValues(alpha: isDark ? 0.7 : 0.92),
        borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        border: Border.all(color: ext.border),
      ),
      padding: const EdgeInsets.all(AppTokens.spacingXl),
      child: child,
    );
  }
}
