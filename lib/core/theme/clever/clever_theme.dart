import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../router/clever_route_transitions.dart';
import 'clever_colors.dart';
import 'clever_dimensions.dart';
import 'clever_typography.dart';

/// Material [ThemeData] configured strictly with Clever 2.0 semantic tokens.
abstract final class CleverTheme {
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme.light(
      primary: CleverColors.surfaceInverse,
      onPrimary: CleverColors.textOnInverse,
      secondary: CleverColors.bgAction,
      onSecondary: CleverColors.textOnAction,
      tertiary: CleverColors.bgAi,
      onTertiary: CleverColors.textOnDark,
      surface: CleverColors.bgCanvas,
      onSurface: CleverColors.textPrimary,
      onSurfaceVariant: CleverColors.textSecondary,
      surfaceContainerHighest: CleverColors.surfaceSelected,
      inverseSurface: CleverColors.surfaceInverse,
      onInverseSurface: CleverColors.textOnInverse,
      outline: CleverColors.borderSubtle,
      outlineVariant: CleverColors.borderSubtle,
      error: CleverColors.bgDanger,
      onError: CleverColors.textOnDark,
    );

    final textTheme = TextTheme(
      displayLarge: CleverTypography.h1.copyWith(
        color: CleverColors.textPrimary,
      ),
      displayMedium: CleverTypography.h2.copyWith(
        color: CleverColors.textPrimary,
      ),
      displaySmall: CleverTypography.h3.copyWith(
        color: CleverColors.textPrimary,
      ),
      headlineLarge: CleverTypography.h2.copyWith(
        color: CleverColors.textPrimary,
      ),
      headlineMedium: CleverTypography.h4.copyWith(
        color: CleverColors.textPrimary,
      ),
      headlineSmall: CleverTypography.h4.copyWith(
        color: CleverColors.textPrimary,
      ),
      titleLarge: CleverTypography.h4.copyWith(color: CleverColors.textPrimary),
      titleMedium: CleverTypography.bodyStrong.copyWith(
        color: CleverColors.textPrimary,
      ),
      titleSmall: CleverTypography.label.copyWith(
        color: CleverColors.textPrimary,
      ),
      bodyLarge: CleverTypography.body.copyWith(
        color: CleverColors.textPrimary,
      ),
      bodyMedium: CleverTypography.bodySm.copyWith(
        color: CleverColors.textPrimary,
      ),
      bodySmall: CleverTypography.caption.copyWith(
        color: CleverColors.textSecondary,
      ),
      labelLarge: CleverTypography.label.copyWith(
        color: CleverColors.textPrimary,
      ),
      labelMedium: CleverTypography.caption.copyWith(
        color: CleverColors.textPrimary,
      ),
      labelSmall: CleverTypography.micro.copyWith(
        color: CleverColors.textSecondary,
      ),
    );

    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(CleverRadius.field),
      borderSide: const BorderSide(
        color: CleverColors.borderSubtle,
        width: CleverStrokes.hairline,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: GoogleFonts.inter().fontFamily,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CleverPageTransitionsBuilder(),
          TargetPlatform.iOS: CleverPageTransitionsBuilder(),
          TargetPlatform.macOS: CleverPageTransitionsBuilder(),
          TargetPlatform.windows: CleverPageTransitionsBuilder(),
          TargetPlatform.linux: CleverPageTransitionsBuilder(),
        },
      ),
      primaryColor: colorScheme.primary,
      scaffoldBackgroundColor: CleverColors.bgCanvas,
      colorScheme: colorScheme,
      textTheme: textTheme,
      listTileTheme: ListTileThemeData(
        titleTextStyle: CleverTypography.bodyStrong.copyWith(
          color: colorScheme.onSurface,
        ),
        subtitleTextStyle: CleverTypography.bodySm.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        leadingAndTrailingTextStyle: CleverTypography.label.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: CleverColors.surfaceInverse,
        selectionColor: CleverColors.surfaceInverse.withValues(alpha: 0.15),
        selectionHandleColor: CleverColors.surfaceInverse,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: CleverColors.bgCanvas,
        foregroundColor: CleverColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CleverColors.surfaceInverse,
          foregroundColor: CleverColors.textOnInverse,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: CleverSpacing.space24,
            vertical: CleverSpacing.space16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CleverRadius.button),
          ),
          textStyle: CleverTypography.label,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: CleverColors.textPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CleverRadius.button),
          ),
          textStyle: CleverTypography.label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CleverColors.textPrimary,
          side: const BorderSide(
            color: CleverColors.borderSubtle,
            width: CleverStrokes.hairline,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: CleverSpacing.space24,
            vertical: CleverSpacing.space16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(CleverRadius.button),
          ),
          textStyle: CleverTypography.label,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CleverColors.surfaceField,
        hintStyle: CleverTypography.bodySm.copyWith(
          color: CleverColors.textSecondary,
        ),
        labelStyle: CleverTypography.label.copyWith(
          color: CleverColors.textSecondary,
        ),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CleverRadius.field),
          borderSide: const BorderSide(
            color: CleverColors.surfaceInverse,
            width: CleverStrokes.focus,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CleverRadius.field),
          borderSide: const BorderSide(
            color: CleverColors.bgDanger,
            width: CleverStrokes.focus,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(CleverRadius.field),
          borderSide: const BorderSide(
            color: CleverColors.bgDanger,
            width: CleverStrokes.focus,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: CleverSpacing.space16,
          vertical: CleverSpacing.space16,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: CleverColors.borderSubtle,
        thickness: CleverStrokes.hairline,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: CleverColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(CleverRadius.card),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: CleverColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(CleverRadius.sheet),
          ),
        ),
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: CleverColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: CleverColors.surfaceInverse,
        headerForegroundColor: CleverColors.textOnInverse,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: CleverColors.bgAction,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CleverColors.surfaceInverse,
        contentTextStyle: CleverTypography.bodySm.copyWith(
          color: CleverColors.textOnInverse,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
