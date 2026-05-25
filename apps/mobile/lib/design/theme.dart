import 'package:cursimob/design/theme_extension.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

export 'theme_extension.dart';

/// Builds [ThemeData] for dark (default) and light modes.
abstract final class AppTheme {
  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        background: AppTokens.darkBackground,
        surface: AppTokens.darkSurface,
        surfaceElevated: AppTokens.darkSurfaceElevated,
        surfaceHigh: AppTokens.darkSurfaceHigh,
        border: AppTokens.darkBorder,
        borderStrong: AppTokens.darkBorderStrong,
        textPrimary: AppTokens.darkTextPrimary,
        textSecondary: AppTokens.darkTextSecondary,
        textMuted: AppTokens.darkTextMuted,
        accent: AppTokens.darkAccent,
        accentMuted: AppTokens.darkAccentMuted,
        accentSoft: AppTokens.darkAccentSoft,
        success: AppTokens.darkSuccess,
        successSoft: AppTokens.darkSuccessSoft,
        warning: AppTokens.darkWarning,
        warningSoft: AppTokens.darkWarningSoft,
        error: AppTokens.darkError,
        errorSoft: AppTokens.darkErrorSoft,
        codeBg: AppTokens.darkCodeBg,
      );

  static ThemeData light() => _build(
        brightness: Brightness.light,
        background: AppTokens.lightBackground,
        surface: AppTokens.lightSurface,
        surfaceElevated: AppTokens.lightSurfaceElevated,
        surfaceHigh: AppTokens.lightSurfaceHigh,
        border: AppTokens.lightBorder,
        borderStrong: AppTokens.lightBorderStrong,
        textPrimary: AppTokens.lightTextPrimary,
        textSecondary: AppTokens.lightTextSecondary,
        textMuted: AppTokens.lightTextMuted,
        accent: AppTokens.lightAccent,
        accentMuted: AppTokens.lightAccentMuted,
        accentSoft: AppTokens.lightAccentSoft,
        success: AppTokens.lightSuccess,
        successSoft: AppTokens.lightSuccessSoft,
        warning: AppTokens.lightWarning,
        warningSoft: AppTokens.lightWarningSoft,
        error: AppTokens.lightError,
        errorSoft: AppTokens.lightErrorSoft,
        codeBg: AppTokens.lightCodeBg,
      );

  static ColorScheme _colorScheme({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceElevated,
    required Color surfaceHigh,
    required Color border,
    required Color textPrimary,
    required Color textSecondary,
    required Color accent,
    required Color accentMuted,
    required Color accentSoft,
    required Color error,
  }) {
    return ColorScheme(
      brightness: brightness,
      primary: accent,
      onPrimary: Colors.white,
      primaryContainer: accentSoft,
      onPrimaryContainer: brightness == Brightness.dark ? Colors.white : accent,
      secondary: accentMuted,
      onSecondary: Colors.white,
      secondaryContainer: accentSoft,
      onSecondaryContainer: brightness == Brightness.dark ? Colors.white : accent,
      tertiary: accentMuted,
      onTertiary: Colors.white,
      tertiaryContainer: accentSoft,
      onTertiaryContainer: brightness == Brightness.dark ? Colors.white : accent,
      error: error,
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: border,
      outlineVariant: border,
      shadow: Colors.black,
      scrim: Colors.black54,
      inverseSurface: textPrimary,
      onInverseSurface: background,
      inversePrimary: accent,
      surfaceTint: Colors.transparent,
      surfaceContainerHighest: surfaceHigh,
      surfaceContainerHigh: surfaceHigh,
      surfaceContainer: surfaceElevated,
      surfaceContainerLow: surface,
      surfaceContainerLowest: background,
    );
  }

  static TextTheme _textTheme(Color textPrimary, Color textSecondary) {
    TextStyle withColor(TextStyle style, Color color) {
      return GoogleFonts.inter(textStyle: style.copyWith(color: color));
    }

    return TextTheme(
      displayLarge: withColor(AppTokens.display, textPrimary),
      displayMedium: withColor(AppTokens.displayLarge, textPrimary),
      headlineSmall: withColor(AppTokens.titleLarge, textPrimary),
      titleLarge: withColor(AppTokens.titleLarge, textPrimary),
      titleMedium: withColor(AppTokens.titleMedium, textPrimary),
      titleSmall: withColor(AppTokens.titleSmall, textPrimary),
      bodyLarge: withColor(AppTokens.bodyLarge, textPrimary),
      bodyMedium: withColor(AppTokens.bodyMedium, textPrimary),
      bodySmall: withColor(AppTokens.bodySmall, textSecondary),
      labelLarge: withColor(AppTokens.titleSmall, textPrimary),
      labelMedium: withColor(AppTokens.labelMedium, textSecondary),
      labelSmall: withColor(AppTokens.labelSmall, textSecondary),
    );
  }

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color surfaceElevated,
    required Color surfaceHigh,
    required Color border,
    required Color borderStrong,
    required Color textPrimary,
    required Color textSecondary,
    required Color textMuted,
    required Color accent,
    required Color accentMuted,
    required Color accentSoft,
    required Color success,
    required Color successSoft,
    required Color warning,
    required Color warningSoft,
    required Color error,
    required Color errorSoft,
    required Color codeBg,
  }) {
    final colorScheme = _colorScheme(
      brightness: brightness,
      background: background,
      surface: surface,
      surfaceElevated: surfaceElevated,
      surfaceHigh: surfaceHigh,
      border: border,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      accent: accent,
      accentMuted: accentMuted,
      accentSoft: accentSoft,
      error: error,
    );

    final isDark = brightness == Brightness.dark;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
    );

    final systemOverlay = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: brightness,
      systemNavigationBarColor: background,
      systemNavigationBarIconBrightness:
          isDark ? Brightness.light : Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      dividerColor: border,
      splashFactory: InkSparkle.splashFactory,
      fontFamily: GoogleFonts.inter().fontFamily,
      textTheme: _textTheme(textPrimary, textSecondary),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: systemOverlay,
        titleTextStyle: GoogleFonts.inter(
          textStyle: AppTokens.titleLarge.copyWith(color: textPrimary),
        ),
        iconTheme: IconThemeData(color: textPrimary, size: 22),
      ),
      iconTheme: IconThemeData(color: textPrimary, size: 22),
      dividerTheme: DividerThemeData(
        color: border,
        space: 1,
        thickness: 1,
      ),
      cardTheme: CardThemeData(
        color: surfaceElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusLg),
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        isDense: false,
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
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide(color: border.withValues(alpha: 0.5)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide(color: error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          borderSide: BorderSide(color: error, width: 1.5),
        ),
        labelStyle: GoogleFonts.inter(
          textStyle: AppTokens.bodyMedium.copyWith(color: textSecondary),
        ),
        floatingLabelStyle: GoogleFonts.inter(
          textStyle: AppTokens.labelMedium.copyWith(color: accent),
        ),
        hintStyle: GoogleFonts.inter(
          textStyle: AppTokens.bodyMedium.copyWith(color: textMuted),
        ),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spacingLg,
          vertical: AppTokens.spacingLg,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: accent.withValues(alpha: 0.3),
          disabledForegroundColor: Colors.white.withValues(alpha: 0.6),
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spacingXl,
            vertical: AppTokens.spacingMd,
          ),
          shape: buttonShape,
          textStyle: GoogleFonts.inter(
            textStyle: AppTokens.titleSmall,
          ),
          elevation: 0,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          shape: buttonShape,
          textStyle: GoogleFonts.inter(textStyle: AppTokens.titleSmall),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          backgroundColor: surface,
          disabledForegroundColor: textSecondary.withValues(alpha: 0.5),
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spacingXl,
            vertical: AppTokens.spacingMd,
          ),
          side: BorderSide(color: borderStrong),
          shape: buttonShape,
          textStyle: GoogleFonts.inter(
            textStyle: AppTokens.titleSmall.copyWith(color: textPrimary),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.spacingMd,
            vertical: AppTokens.spacingSm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          ),
          textStyle: GoogleFonts.inter(textStyle: AppTokens.titleSmall),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textPrimary,
          highlightColor: surfaceHigh,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: accentSoft,
        secondarySelectedColor: accentSoft,
        disabledColor: surface,
        labelStyle: GoogleFonts.inter(
          textStyle: AppTokens.bodySmall.copyWith(
            color: textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        secondaryLabelStyle: GoogleFonts.inter(
          textStyle: AppTokens.bodySmall.copyWith(
            color: accent,
            fontWeight: FontWeight.w600,
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spacingMd,
          vertical: AppTokens.spacingXs,
        ),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          side: BorderSide(color: border),
        ),
        textStyle: GoogleFonts.inter(
          textStyle: AppTokens.bodyMedium.copyWith(color: textPrimary),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: borderStrong,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radius2xl),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusXl),
          side: BorderSide(color: border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceHigh,
        contentTextStyle: GoogleFonts.inter(
          textStyle: AppTokens.bodyMedium.copyWith(color: textPrimary),
        ),
        actionTextColor: accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        ),
      ),
      bannerTheme: MaterialBannerThemeData(
        backgroundColor: surfaceElevated,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        contentTextStyle: GoogleFonts.inter(
          textStyle: AppTokens.bodyMedium.copyWith(color: textPrimary),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spacingLg,
          vertical: AppTokens.spacingMd,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: border,
        circularTrackColor: border,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusXl),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: textSecondary,
        textColor: textPrimary,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.spacingLg,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: surfaceHigh,
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          border: Border.all(color: border),
        ),
        textStyle: GoogleFonts.inter(
          textStyle: AppTokens.bodySmall.copyWith(color: textPrimary),
        ),
      ),
      extensions: [
        AppThemeExtension(
          surfaceElevated: surfaceElevated,
          surfaceHigh: surfaceHigh,
          border: border,
          borderStrong: borderStrong,
          textSecondary: textSecondary,
          textMuted: textMuted,
          accentSoft: accentSoft,
          success: success,
          successSoft: successSoft,
          warning: warning,
          warningSoft: warningSoft,
          errorSoft: errorSoft,
          codeBg: codeBg,
        ),
      ],
    );
  }
}
