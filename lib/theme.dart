import 'package:flutter/material.dart';

ThemeData buildTheme() {
  const colorTeal = Color(0xFF00897B);
  const colorBackground = Color(0xFFF5F5F5);
  const colorSecondaryText = Color(0xFF757575);

  final baseScheme = ColorScheme.fromSeed(
    seedColor: colorTeal,
    brightness: Brightness.light,
  );

  final colorScheme = baseScheme.copyWith(
    primary: colorTeal,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: Colors.black87,
    error: Colors.red,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: colorBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: colorTeal,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
    textTheme: const TextTheme(
      // Name text: 16sp, bold
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
      // Secondary text: 14sp, grey #757575
      bodyMedium: TextStyle(
        fontSize: 14,
        color: colorSecondaryText,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colorTeal,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      errorStyle: TextStyle(color: Colors.red),
    ),
  );
}