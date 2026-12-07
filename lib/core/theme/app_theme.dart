import 'package:flutter/material.dart';

abstract final class AppTheme {
  static const cream = Color(0xFFFFF6E8);
  static const ink = Color(0xFF302321);
  static const muted = Color(0xFF6B5049);
  static const rose = Color(0xFFAA3854);
  static const blush = Color(0xFFF5DCE1);
  static const sage = Color(0xFF92AB95);
  static const paleSage = Color(0xFFE3EADB);
  static const paper = Color(0xFFFFFCF6);
  static const rule = Color(0xFFDECBC1);

  static final light = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: rose).copyWith(
      primary: rose,
      onPrimary: paper,
      surface: cream,
      onSurface: ink,
      onSurfaceVariant: muted,
      outlineVariant: rule,
      secondaryContainer: paleSage,
      onSecondaryContainer: ink,
    ),
    scaffoldBackgroundColor: cream,
    dividerColor: rule,
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: TextStyle(
        color: ink,
        fontWeight: FontWeight.w700,
        fontSize: 17,
      ),
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontFamily: 'serif',
        fontSize: 76,
        height: .98,
        letterSpacing: -3,
        fontWeight: FontWeight.w700,
      ),
      displayMedium: TextStyle(
        fontFamily: 'serif',
        fontSize: 50,
        height: 1,
        letterSpacing: -1.8,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: TextStyle(
        fontFamily: 'serif',
        fontSize: 34,
        height: 1.07,
        letterSpacing: -.6,
        fontWeight: FontWeight.w700,
      ),
      titleLarge: TextStyle(
        fontFamily: 'serif',
        fontSize: 24,
        height: 1.16,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(fontSize: 17, height: 1.42),
      bodyMedium: TextStyle(fontSize: 15, height: 1.4),
      labelSmall: TextStyle(
        fontSize: 12,
        height: 1.4,
        fontWeight: FontWeight.w700,
        letterSpacing: .6,
      ),
    ).apply(bodyColor: ink, displayColor: ink),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: rose,
        foregroundColor: paper,
        minimumSize: const Size(48, 54),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: paper,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );

  static const wine = Color(0xFF4A2438);
  static const petal = Color(0xFFFFC1D1);
  static const wineMuted = Color(0xFFF0CED9);

  static final quizWine = light.copyWith(
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: rose,
          brightness: Brightness.dark,
        ).copyWith(
          surface: wine,
          onSurface: cream,
          onSurfaceVariant: wineMuted,
          primary: petal,
          onPrimary: ink,
          secondaryContainer: const Color(0xFF714458),
          onSecondaryContainer: cream,
          outlineVariant: const Color(0xFF956979),
        ),
    scaffoldBackgroundColor: wine,
    dividerColor: const Color(0xFF956979),
    textTheme: light.textTheme.apply(bodyColor: cream, displayColor: cream),
    appBarTheme: light.appBarTheme.copyWith(
      backgroundColor: wine,
      foregroundColor: cream,
      titleTextStyle: light.appBarTheme.titleTextStyle?.copyWith(color: cream),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: light.elevatedButtonTheme.style?.merge(
        ElevatedButton.styleFrom(backgroundColor: petal, foregroundColor: ink),
      ),
    ),
  );
}
