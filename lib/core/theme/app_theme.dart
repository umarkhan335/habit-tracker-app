import 'package:flutter/material.dart';

class AppTheme {
  static const Color _primaryPurple = Color(0xFF7C3AED);
  static const Color _lightScaffoldBg = Color(0xFFF8F7FF);
  static const Color _darkScaffoldBg = Color(0xFF0D0D1A);
  static const Color _darkCardColor = Color(0xFF1A1A2E);

  static const _buttonTextStyle = TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 16,
  );

  static InputDecorationTheme _inputTheme(Color fillColor, Color borderColor) =>
      InputDecorationTheme(
        filled: true,
        fillColor: fillColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: _primaryPurple, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      );

  static ElevatedButtonThemeData get _buttonTheme => ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryPurple,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: _buttonTextStyle,
        ),
      );

  static CardThemeData get _cardTheme => CardThemeData(
        elevation: 0,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryPurple,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: _lightScaffoldBg,
        cardColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: _lightScaffoldBg,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
          iconTheme: IconThemeData(color: Color(0xFF1A1A2E)),
        ),
        cardTheme: _cardTheme.copyWith(color: Colors.white),
        inputDecorationTheme: _inputTheme(Colors.white, const Color(0xFFE5E7EB)),
        elevatedButtonTheme: _buttonTheme,
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _primaryPurple,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: _darkScaffoldBg,
        cardColor: _darkCardColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: _darkScaffoldBg,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
          iconTheme: IconThemeData(color: Colors.white),
        ),
        cardTheme: _cardTheme.copyWith(color: _darkCardColor),
        inputDecorationTheme: _inputTheme(_darkCardColor, const Color(0xFF374151)),
        elevatedButtonTheme: _buttonTheme,
      );
}
