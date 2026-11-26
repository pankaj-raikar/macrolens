import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NutriColors {
  // Primary - Forest Green
  static const primary = Color(0xFF176a21);
  static const primaryContainer = Color(0xFF9df197);
  static const onPrimary = Color(0xFFd1ffc8);
  static const onPrimaryContainer = Color(0xFF005c15);
  static const primaryFixed = Color(0xFF9df197);
  static const primaryFixedDim = Color(0xFF90e28a);
  static const primaryDim = Color(0xFF025d16);

  // Secondary - Warm Terra
  static const secondary = Color(0xFF775346);
  static const secondaryContainer = Color(0xFFf7c7b7);
  static const onSecondary = Color(0xFFffefeb);
  static const onSecondaryContainer = Color(0xFF603f33);

  // Tertiary - Lime
  static const tertiary = Color(0xFF3c6600);
  static const tertiaryContainer = Color(0xFFc1fd7c);
  static const onTertiary = Color(0xFFd9ffab);
  static const onTertiaryContainer = Color(0xFF396100);

  // Surface
  static const surface = Color(0xFFf5f7f5);
  static const surfaceBright = Color(0xFFf5f7f5);
  static const surfaceDim = Color(0xFFd1d5d3);
  static const surfaceContainerLowest = Color(0xFFffffff);
  static const surfaceContainerLow = Color(0xFFeff1ef);
  static const surfaceContainer = Color(0xFFe6e9e7);
  static const surfaceContainerHigh = Color(0xFFe0e3e1);
  static const surfaceContainerHighest = Color(0xFFd9dedb);

  // On Surface
  static const onSurface = Color(0xFF2c2f2e);
  static const onSurfaceVariant = Color(0xFF595c5b);
  static const outline = Color(0xFF747776);
  static const outlineVariant = Color(0xFFabaeac);

  // Error
  static const error = Color(0xFFb02500);
  static const errorContainer = Color(0xFFf95630);
  static const errorDim = Color(0xFFb92902);
  static const onError = Color(0xFFffefec);
}

class NutriTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: NutriColors.primary,
      onPrimary: NutriColors.onPrimary,
      primaryContainer: NutriColors.primaryContainer,
      onPrimaryContainer: NutriColors.onPrimaryContainer,
      secondary: NutriColors.secondary,
      onSecondary: NutriColors.onSecondary,
      secondaryContainer: NutriColors.secondaryContainer,
      onSecondaryContainer: NutriColors.onSecondaryContainer,
      tertiary: NutriColors.tertiary,
      onTertiary: NutriColors.onTertiary,
      tertiaryContainer: NutriColors.tertiaryContainer,
      onTertiaryContainer: NutriColors.onTertiaryContainer,
      error: NutriColors.error,
      onError: NutriColors.onError,
      surface: NutriColors.surface,
      onSurface: NutriColors.onSurface,
      surfaceContainerHighest: NutriColors.surfaceContainerHighest,
      outline: NutriColors.outline,
      outlineVariant: NutriColors.outlineVariant,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: NutriColors.surface,
      textTheme: TextTheme(
        displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 57, fontWeight: FontWeight.w800, letterSpacing: -2,
          color: NutriColors.onSurface,
        ),
        displayMedium: GoogleFonts.plusJakartaSans(
          fontSize: 45, fontWeight: FontWeight.w800, letterSpacing: -1.5,
          color: NutriColors.onSurface,
        ),
        displaySmall: GoogleFonts.plusJakartaSans(
          fontSize: 36, fontWeight: FontWeight.w700, letterSpacing: -1,
          color: NutriColors.onSurface,
        ),
        headlineLarge: GoogleFonts.plusJakartaSans(
          fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5,
          color: NutriColors.onSurface,
        ),
        headlineMedium: GoogleFonts.plusJakartaSans(
          fontSize: 28, fontWeight: FontWeight.w700,
          color: NutriColors.onSurface,
        ),
        headlineSmall: GoogleFonts.plusJakartaSans(
          fontSize: 24, fontWeight: FontWeight.w700,
          color: NutriColors.onSurface,
        ),
        titleLarge: GoogleFonts.manrope(
          fontSize: 22, fontWeight: FontWeight.w700,
          color: NutriColors.onSurface,
        ),
        titleMedium: GoogleFonts.manrope(
          fontSize: 16, fontWeight: FontWeight.w600,
          color: NutriColors.onSurface,
        ),
        titleSmall: GoogleFonts.manrope(
          fontSize: 14, fontWeight: FontWeight.w600,
          color: NutriColors.onSurface,
        ),
        bodyLarge: GoogleFonts.manrope(
          fontSize: 16, fontWeight: FontWeight.w400,
          color: NutriColors.onSurface,
        ),
        bodyMedium: GoogleFonts.manrope(
          fontSize: 14, fontWeight: FontWeight.w400,
          color: NutriColors.onSurface,
        ),
        bodySmall: GoogleFonts.manrope(
          fontSize: 12, fontWeight: FontWeight.w400,
          color: NutriColors.onSurfaceVariant,
        ),
        labelLarge: GoogleFonts.manrope(
          fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: 0.5,
          color: NutriColors.onSurface,
        ),
        labelMedium: GoogleFonts.manrope(
          fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5,
          color: NutriColors.onSurface,
        ),
        labelSmall: GoogleFonts.manrope(
          fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8,
          color: NutriColors.onSurfaceVariant,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: NutriColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 24, fontWeight: FontWeight.w800,
          color: NutriColors.primary, letterSpacing: -0.5,
        ),
        iconTheme: const IconThemeData(color: NutriColors.primary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: NutriColors.surfaceContainerLowest,
        indicatorColor: NutriColors.primaryContainer.withOpacity(0.6),
        labelTextStyle: WidgetStateProperty.all(
          GoogleFonts.manrope(
            fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8,
          ),
        ),
      ),
      cardTheme:  CardThemeData(
      color: NutriColors.surfaceContainerLowest,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: NutriColors.primary,
          foregroundColor: NutriColors.onPrimary,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 16, fontWeight: FontWeight.w700,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NutriColors.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: NutriColors.primary, width: 2),
        ),
        hintStyle: GoogleFonts.manrope(
          color: NutriColors.onSurfaceVariant.withOpacity(0.6),
          fontSize: 14,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
    );
  }
}
