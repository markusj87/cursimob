import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Builds [ThemeData] for dark (default) and light modes.
abstract final class AppTheme {
  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        background: AppTokens.darkBackground,
        surface: AppTokens.darkSurface,
        surfaceElevated: AppTokens.darkSurfaceElevated,
        border: AppTokens.darkBorder,
        textPrimary: AppTokens.darkTextPrimary,
        textSecondary: AppTokens.darkTextSecondary,
        accent: AppTokens.darkAccent,
        accentMuted: AppTokens.darkAccentMuted,
        success: AppTokens.darkSuccess,
        warning: AppTokens.darkWarning,
        error: AppTokens.darkError,
        codeBg: AppTokens.darkCodeBg,
      );

  static ThemeData light() => _build(
        brightness: Brightness.light,
        background: AppTokens.lightBackground,
        surface: AppTokens.lightSurface,
        surfaceElevated: AppTokens.lightSurfaceElevated,
        border: AppTokens.lightBorder,
        textPrimary: AppTokens.lightTextPrimary,
        textSecondary: AppTokens.lightTextSecondary,
        accent: AppTokens.lightAccent,
        accentMuted: AppTokens.lightAccentMuted,
        success: AppTokens.lightSuccess,
        warning: AppTokens.lightWarning,
        error: AppTokens.lightError,
        codeBg: AppTokens.lightCodeBg,
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceElevated,
    required Color border,
    required Color textPrimary,
    required Color textSecondary,
    required Color accent,
    required Color accentMuted,
    required Color success,
    required Color warning,
    required Color error,
    required Color codeBg,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: Colors.white,
      secondary: accentMuted,
      onSecondary: textPrimary,
      error: error,
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: background,
      colorScheme: colorScheme,
      dividerColor: border,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTokens.titleLarge.copyWith(color: textPrimary),
      ),
      cardTheme: CardThemeData(
        color: surfaceElevated,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
        labelStyle: AppTokens.bodyMedium.copyWith(color: textSecondary),
        hintStyle: AppTokens.bodyMedium.copyWith(color: textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spacingLg,
          vertical: AppTokens.spacingMd,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spacingXl,
            vertical: AppTokens.spacingMd,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
          textStyle: AppTokens.labelMedium,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: AppTokens.labelMedium,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surfaceElevated,
        selectedColor: accentMuted,
        labelStyle: AppTokens.labelMedium.copyWith(color: textPrimary),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radiusXl),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceElevated,
        contentTextStyle: AppTokens.bodyMedium.copyWith(color: textPrimary),
        behavior: SnackBarBehavior.floating,
      ),
      textTheme: GoogleFonts.interTextTheme(
        TextTheme(
          displayLarge: AppTokens.displayLarge.copyWith(color: textPrimary),
          titleLarge: AppTokens.titleLarge.copyWith(color: textPrimary),
          titleMedium: AppTokens.titleMedium.copyWith(color: textPrimary),
          bodyLarge: AppTokens.bodyLarge.copyWith(color: textPrimary),
          bodyMedium: AppTokens.bodyMedium.copyWith(color: textPrimary),
          labelMedium: AppTokens.labelMedium.copyWith(color: textSecondary),
        ),
      ),
      extensions: [
        AppThemeExtension(
          surfaceElevated: surfaceElevated,
          border: border,
          textSecondary: textSecondary,
          success: success,
          warning: warning,
          codeBg: codeBg,
        ),
      ],
    );
  }
}

/// Extra theme values not covered by [ThemeData].
class AppThemeExtension extends ThemeExtension<AppThemeExtension> {
  const AppThemeExtension({
    required this.surfaceElevated,
    required this.border,
    required this.textSecondary,
    required this.success,
    required this.warning,
    required this.codeBg,
  });

  final Color surfaceElevated;
  final Color border;
  final Color textSecondary;
  final Color success;
  final Color warning;
  final Color codeBg;

  static AppThemeExtension of(BuildContext context) =>
      Theme.of(context).extension<AppThemeExtension>()!;

  @override
  AppThemeExtension copyWith({
    Color? surfaceElevated,
    Color? border,
    Color? textSecondary,
    Color? success,
    Color? warning,
    Color? codeBg,
  }) {
    return AppThemeExtension(
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textSecondary: textSecondary ?? this.textSecondary,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      codeBg: codeBg ?? this.codeBg,
    );
  }

  @override
  AppThemeExtension lerp(AppThemeExtension? other, double t) {
    if (other == null) return this;
    return AppThemeExtension(
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      codeBg: Color.lerp(codeBg, other.codeBg, t)!,
    );
  }
}
