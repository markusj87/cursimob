import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';

/// A surface card with consistent radius, border, and optional tap behaviour.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppTokens.spacingLg),
    this.onTap,
    this.background,
    this.borderColor,
    this.borderRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? background;
  final Color? borderColor;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final ext = AppThemeExtension.of(context);
    final radius = borderRadius ?? BorderRadius.circular(AppTokens.radiusLg);
    final shape = RoundedRectangleBorder(
      borderRadius: radius,
      side: BorderSide(color: borderColor ?? ext.border),
    );

    return Material(
      color: background ?? ext.surfaceElevated,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
