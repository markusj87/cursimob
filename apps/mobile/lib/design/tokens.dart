import 'package:flutter/material.dart';

/// Cursimob design tokens.
///
/// A modern, restrained palette inspired by editor UIs (Cursor/Linear/Vercel)
/// with a single accent that works on both light and dark surfaces.
abstract final class AppTokens {
  // Dark palette
  static const darkBackground = Color(0xFF0A0A0C);
  static const darkSurface = Color(0xFF111114);
  static const darkSurfaceElevated = Color(0xFF17171B);
  static const darkSurfaceHigh = Color(0xFF1E1E24);
  static const darkBorder = Color(0xFF24242B);
  static const darkBorderStrong = Color(0xFF33333D);
  static const darkTextPrimary = Color(0xFFF5F5F7);
  static const darkTextSecondary = Color(0xFF9A9AA5);
  static const darkTextMuted = Color(0xFF6E6E78);
  static const darkAccent = Color(0xFF8C7CFF);
  static const darkAccentMuted = Color(0xFF5949E0);
  static const darkAccentSoft = Color(0xFF2A2547);
  static const darkSuccess = Color(0xFF4ADE80);
  static const darkSuccessSoft = Color(0xFF15321F);
  static const darkWarning = Color(0xFFFBBF24);
  static const darkWarningSoft = Color(0xFF3A2A0C);
  static const darkError = Color(0xFFFB7185);
  static const darkErrorSoft = Color(0xFF3A1A21);
  static const darkCodeBg = Color(0xFF0D0D10);

  // Light palette
  static const lightBackground = Color(0xFFFBFBFD);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceElevated = Color(0xFFF6F6F9);
  static const lightSurfaceHigh = Color(0xFFEFEFF3);
  static const lightBorder = Color(0xFFE6E6EC);
  static const lightBorderStrong = Color(0xFFCDCDD6);
  static const lightTextPrimary = Color(0xFF0D0D10);
  static const lightTextSecondary = Color(0xFF5B5B66);
  static const lightTextMuted = Color(0xFF8A8A95);
  static const lightAccent = Color(0xFF5B4FE8);
  static const lightAccentMuted = Color(0xFF8073FF);
  static const lightAccentSoft = Color(0xFFEDEAFF);
  static const lightSuccess = Color(0xFF1B9E55);
  static const lightSuccessSoft = Color(0xFFE7F8EE);
  static const lightWarning = Color(0xFFE09A00);
  static const lightWarningSoft = Color(0xFFFFF6E0);
  static const lightError = Color(0xFFE03A4D);
  static const lightErrorSoft = Color(0xFFFEE9EC);
  static const lightCodeBg = Color(0xFFF1F1F5);

  // Spacing scale
  static const spacingXs = 4.0;
  static const spacingSm = 8.0;
  static const spacingMd = 12.0;
  static const spacingLg = 16.0;
  static const spacingXl = 24.0;
  static const spacingXxl = 32.0;
  static const spacing3xl = 48.0;

  // Radii
  static const radiusXs = 6.0;
  static const radiusSm = 8.0;
  static const radiusMd = 12.0;
  static const radiusLg = 16.0;
  static const radiusXl = 22.0;
  static const radius2xl = 28.0;
  static const radiusPill = 999.0;

  // Typography
  static const fontFamily = 'Inter';
  static const fontFamilyMono = 'JetBrains Mono';

  static const display = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    height: 1.15,
  );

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
    letterSpacing: -0.1,
    height: 1.35,
  );

  static const titleSmall = TextStyle(
    fontSize: 14,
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
    height: 1.5,
  );

  static const bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );

  static const labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    height: 1.3,
  );

  static const labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.6,
    height: 1.2,
  );

  static const code = TextStyle(
    fontFamily: fontFamilyMono,
    fontSize: 13,
    height: 1.5,
  );

  // Animations
  static const motionShort = Duration(milliseconds: 160);
  static const motionMedium = Duration(milliseconds: 240);
}
