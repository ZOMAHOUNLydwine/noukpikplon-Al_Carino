import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color surface = Color(0xFFFBFFE2);
  static const Color primary = Color(0xFF2E7300);
  static const Color primaryContainer = Color(0xFF84FB42);
  static const Color onPrimaryContainer = Color(0xFF245C00);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF313C0F);
  static const Color onSurfaceVariant = Color(0xFF5D6938);
  static const Color secondary = Color(0xFF006B99);
  static const Color secondaryContainer = Color(0xFFA3D8FF);
  static const Color tertiary = Color(0xFF945500);
  static const Color tertiaryContainer = Color(0xFFFF9810);
  static const Color error = Color(0xFFBE2D06);
  static const Color errorContainer = Color(0xFFF95630);
  static const Color surfaceContainerHighest = Color(0xFFDDF19F);
  static const Color surfaceContainerHigh = Color(0xFFE4F6A9);
  static const Color surfaceContainerLow = Color(0xFFF3FFCA);
  static const Color surfaceVariant = Color(0xFFDDF19F);
  static const Color tertiaryFixed = Color(0xFFFF9810);
  static const Color outline = Color(0xFF798651);

  static const Color surfaceContainer = Color(0xFFEAFBB2);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceBright = Color(0xFFFBFFE2);
  static const Color secondaryFixedDim = Color(0xFF80CCFF);
  static const Color outlineVariant = Color(0xFFB2BF85);
  static const Color primaryDim = Color(0xFF286500);
  static const Color tertiaryDim = Color(0xFF834B00);
  static const Color onTertiaryContainer = Color(0xFF4B2800);
  static const Color onSecondaryContainer = Color(0xFF004C6E);
  static const Color background = Color(0xFFFBFFE2);
  static const Color onErrorContainer = Color(0xFF520C00);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color secondaryDim = Color(0xFF005E87);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryFixed = Color(0xFFA3D8FF);
  static const Color primaryFixed = Color(0xFF84FB42);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.surface,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        primaryContainer: AppColors.primaryContainer,
        secondary: AppColors.secondary,
        secondaryContainer: AppColors.secondaryContainer,
        tertiary: AppColors.tertiary,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: AppColors.onPrimary,
        onSurface: AppColors.onSurface,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.plusJakartaSans(
          color: AppColors.onSurface,
          fontWeight: FontWeight.w800,
        ),
        displayMedium: GoogleFonts.plusJakartaSans(
          color: AppColors.onSurface,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: GoogleFonts.plusJakartaSans(
          color: AppColors.onSurface,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: GoogleFonts.beVietnamPro(
          color: AppColors.onSurface,
        ),
        bodyMedium: GoogleFonts.beVietnamPro(
          color: AppColors.onSurface,
        ),
        labelLarge: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
