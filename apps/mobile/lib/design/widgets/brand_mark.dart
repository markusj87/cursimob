import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';

/// Cursimob mark: rounded tile with a gradient and editor cursor glyph.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56, this.showShadow = true});

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(accent, Colors.white, 0.1)!,
            Color.lerp(accent, Colors.black, 0.15)!,
          ],
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: isDark ? 0.45 : 0.3),
                  blurRadius: size * 0.55,
                  offset: Offset(0, size * 0.18),
                ),
              ]
            : null,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1,
        ),
      ),
      child: Center(
        child: Text(
          '>_',
          style: TextStyle(
            fontFamily: AppTokens.fontFamilyMono,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.36,
            color: Colors.white,
            height: 1,
            letterSpacing: -0.5,
          ),
        ),
      ),
    );
  }
}

/// Compact horizontal wordmark: brand glyph + name.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandMark(size: size, showShadow: false),
        SizedBox(width: size * 0.4),
        Text(
          'cursimob',
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: size * 0.58,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
          ),
        ),
      ],
    );
  }
}
