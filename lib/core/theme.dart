import 'package:flutter/material.dart';

class AppTheme {
  // Light Vintage Palette (Off-white)
  static const Color paperBackground = Color(0xFFFAF9F6); // Slightly more off-white than previous
  static const Color primaryText = Color(0xFF000000);
  static const Color secondaryText = Color(0xFF333333);
  static const Color borders = Color(0xFF000000);

  // Dark Vintage Palette (Monochrome Black & White)
  static const Color darkPaperBackground = Color(0xFF000000); // Pure Black
  static const Color darkPrimaryText = Color(0xFFFFFFFF); // Pure White
  static const Color darkSecondaryText = Color(0xFFB0B0B0); // Light Gray for depth
  static const Color darkBorders = Color(0xFFFFFFFF); // Pure White borders

  // Custom Font Families
  static const String headingFont = 'OldEnglishTextMT';
  static const String bodyFont = 'Clarendon';

  // Typography
  static TextTheme textTheme = const TextTheme(
    displayLarge: TextStyle(
      fontFamily: headingFont,
      fontWeight: FontWeight.w400,
      letterSpacing: 1.2,
    ),
    displayMedium: TextStyle(
      fontFamily: headingFont,
      fontWeight: FontWeight.w400,
      letterSpacing: 1.0,
    ),
    displaySmall: TextStyle(
      fontFamily: headingFont,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.8,
    ),
    headlineMedium: TextStyle(
      fontFamily: headingFont,
      fontWeight: FontWeight.w400,
    ),
    titleLarge: TextStyle( // For sub-headlines
      fontFamily: bodyFont,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(
      fontFamily: bodyFont,
      fontSize: 16,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontFamily: bodyFont,
      fontSize: 14,
      height: 1.4,
    ),
    bodySmall: TextStyle(
      fontFamily: bodyFont,
      fontSize: 12,
    ),
    labelSmall: TextStyle(
      fontFamily: bodyFont,
      fontSize: 10,
      fontStyle: FontStyle.italic,
    ),
  );

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: paperBackground,
      colorScheme: const ColorScheme.light(
        primary: primaryText,
        secondary: secondaryText,
        surface: paperBackground,
        onSurface: primaryText,
      ),
      textTheme: textTheme.apply(
        bodyColor: primaryText,
        displayColor: primaryText,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: paperBackground,
        foregroundColor: primaryText,
        elevation: 0,
        centerTitle: true,
      ),
      dividerTheme: const DividerThemeData(
        color: borders,
        thickness: 1.0,
        space: 1.0,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkPaperBackground,
      colorScheme: const ColorScheme.dark(
        primary: darkPrimaryText,
        secondary: darkSecondaryText,
        surface: darkPaperBackground,
        onSurface: darkPrimaryText,
      ),
      textTheme: textTheme.apply(
        bodyColor: darkPrimaryText,
        displayColor: darkPrimaryText,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: darkPaperBackground,
        foregroundColor: darkPrimaryText,
        elevation: 0,
        centerTitle: true,
      ),
      dividerTheme: const DividerThemeData(
        color: darkBorders,
        thickness: 1.0,
        space: 1.0,
      ),
    );
  }
}
