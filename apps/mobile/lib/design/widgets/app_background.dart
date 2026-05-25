import 'package:flutter/material.dart';

/// Subtle layered background with a soft accent glow.
///
/// Designed to sit behind hero screens (splash, auth) without overwhelming
/// the content. Works for both light and dark themes.
class AppBackground extends StatelessWidget {
  const AppBackground({
    super.key,
    required this.child,
    this.intensity = 1.0,
  });

  final Widget child;

  /// Multiplies glow opacity. Use lower values for content-dense screens.
  final double intensity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    final background = theme.scaffoldBackgroundColor;

    return DecoratedBox(
      decoration: BoxDecoration(color: background),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -180,
            left: -80,
            right: -80,
            height: 420,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.5),
                    radius: 0.9,
                    colors: [
                      accent.withValues(
                        alpha: (isDark ? 0.28 : 0.18) * intensity,
                      ),
                      accent.withValues(
                        alpha: (isDark ? 0.08 : 0.05) * intensity,
                      ),
                      Colors.transparent,
                    ],
                    stops: const [0, 0.5, 1],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            right: -100,
            width: 320,
            height: 320,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(
                        alpha: (isDark ? 0.18 : 0.08) * intensity,
                      ),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
