import 'package:flutter/material.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF2E7D32), // Vert Agricole
      primary: const Color(0xFF2E7D32),
      secondary: const Color(0xFF81C784),
      tertiary: const Color(0xFFFFB74D), // Couleur terre/soleil
      background: const Color(0xFFF1F8E9),
    ),
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      backgroundColor: Color(0xFF2E7D32),
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      filled: true,
      fillColor: Colors.white,
    ),
    fontFamily: 'Roboto',
  );
}
