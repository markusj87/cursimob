import 'package:flutter/material.dart';

/// Cursor-inspired design tokens for light and dark themes.
abstract final class AppTokens {
  // Dark palette (default)
  static const darkBackground = Color(0xFF0B0B0C);
  static const darkSurface = Color(0xFF141416);
  static const darkSurfaceElevated = Color(0xFF1C1C1F);
  static const darkBorder = Color(0xFF2A2A2E);
  static const darkTextPrimary = Color(0xFFF2F2F3);
  static const darkTextSecondary = Color(0xFF9B9BA4);
  static const darkAccent = Color(0xFF7C6CFF);
  static const darkAccentMuted = Color(0xFF4B3FD6);
  static const darkSuccess = Color(0xFF3DDC84);
  static const darkWarning = Color(0xFFFFB020);
  static const darkError = Color(0xFFFF5C5C);
  static const darkCodeBg = Color(0xFF0F0F12);

  // Light palette
  static const lightBackground = Color(0xFFFAFAFB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceElevated = Color(0xFFF4F4F6);
  static const lightBorder = Color(0xFFE4E4E8);
  static const lightTextPrimary = Color(0xFF111114);
  static const lightTextSecondary = Color(0xFF6B6B76);
  static const lightAccent = Color(0xFF5B4FE8);
  static const lightAccentMuted = Color(0xFFEBE9FF);
  static const lightSuccess = Color(0xFF1B9E55);
  static const lightWarning = Color(0xFFE09A00);
  static const lightError = Color(0xFFD93A3A);
  static const lightCodeBg = Color(0xFFF0F0F4);

  // Spacing scale
  static const spacingXs = 4.0;
  static const spacingSm = 8.0;
  static const spacingMd = 12.0;
  static const spacingLg = 16.0;
  static const spacingXl = 24.0;
  static const spacingXxl = 32.0;

  // Radius
  static const radiusSm = 6.0;
  static const radiusMd = 10.0;
  static const radiusLg = 14.0;
  static const radiusXl = 20.0;

  // Typography
  static const fontFamily = 'Inter';
  static const fontFamilyMono = 'JetBrains Mono';

  static const displayLarge = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const titleLarge = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.3,
  );

  static const titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.35,
  );

  static const bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );

  static const bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  static const labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    height: 1.3,
  );

  static const code = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 13,
    height: 1.4,
  );
}
