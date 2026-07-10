import 'package:flutter/material.dart';

/// Defines the application's theme data for CalorieCam.
/// Adheres to Material 3 guidelines with a 'sunlit wellness-lab' aesthetic.
class AppTheme {
  // USER_DECISION: Primary color #4CAF50, background #F7F5EF, text #1E2A22 from design intent
  static const Color _primaryColor = Color(0xFF4CAF50);
  static const Color _backgroundColor = Color(0xFFF7F5EF);
  static const Color _textColor = Color(0xFF1E2A22);
  static const Color _secondaryColor = Color(0xFF7CB342);
  static const Color _accentColor = Color(0xFFFFB300);

  // ARCHITECTURE: Using ColorScheme.fromSeed for Material 3 theming
  static final ColorScheme _lightColorScheme = ColorScheme.fromSeed(
    seedColor: _primaryColor,
    brightness: Brightness.light,
    surface: _backgroundColor, // General background color
    onSurface: _textColor,
    primary: _primaryColor,
    onPrimary: Colors.white,
    secondary: _secondaryColor,
    onSecondary: Colors.white,
    tertiary: _accentColor, // Mapping accent to tertiary
    onTertiary: Colors.black,
    error: Colors.red.shade700,
    onError: Colors.white);

  // ARCHITECTURE: Typography based on 'technical' mood and 'comfortable' density
  static final TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(fontSize: 40.0, fontWeight: FontWeight.bold, color: _textColor), // display: 40
    headlineLarge: TextStyle(fontSize: 30.0, fontWeight: FontWeight.bold, color: _textColor), // headline: 30
    titleLarge: TextStyle(fontSize: 22.0, fontWeight: FontWeight.w600, color: _textColor), // title: 22
    bodyLarge: TextStyle(fontSize: 16.0, color: _textColor), // body: 16
    bodyMedium: TextStyle(fontSize: 14.0, color: _textColor.withOpacity(0.8)),
    labelLarge: TextStyle(fontSize: 13.0, fontWeight: FontWeight.w500, color: _textColor), // label: 13
    labelMedium: TextStyle(fontSize: 11.0, color: _textColor.withOpacity(0.7)), // caption: 11
  );

  /// Returns the light theme data for the application.
  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: _lightColorScheme,
      textTheme: _textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: _lightColorScheme.surface,
        foregroundColor: _lightColorScheme.onSurface,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: _textTheme.titleLarge?.copyWith(color: _textColor)),
      cardTheme: CardTheme(
        color: _lightColorScheme.surfaceContainerHighest, // Use a slightly darker surface for cards
        elevation: 1, // subtle elevation
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // md corner radius
        margin: const EdgeInsets.all(8.0)),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _lightColorScheme.primary,
          foregroundColor: _lightColorScheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // md corner radius
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16), // comfortable density
          textStyle: _textTheme.labelLarge?.copyWith(fontWeight: FontWeight.bold),
          elevation: 3, // raised elevation
        )),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _lightColorScheme.primary,
          side: BorderSide(color: _lightColorScheme.primary, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), // md corner radius
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16), // comfortable density
          textStyle: _textTheme.labelLarge,
          elevation: 0, // flat elevation
        )),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _lightColorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), // sm corner radius
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // comfortable density
          textStyle: _textTheme.labelLarge)),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightColorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8), // sm corner radius
          borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: _lightColorScheme.primary, width: 2)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // comfortable density
        labelStyle: _textTheme.bodyMedium,
        hintStyle: _textTheme.bodyMedium?.copyWith(color: _textColor.withOpacity(0.5))),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _lightColorScheme.surface,
        indicatorColor: _lightColorScheme.primary.withOpacity(0.1),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return _textTheme.labelMedium?.copyWith(color: _lightColorScheme.primary, fontWeight: FontWeight.bold);
            }
            return _textTheme.labelMedium?.copyWith(color: _lightColorScheme.onSurface.withOpacity(0.7));
          }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (Set<WidgetState> states) {
            if (states.contains(WidgetState.selected)) {
              return IconThemeData(color: _lightColorScheme.primary);
            }
            return IconThemeData(color: _lightColorScheme.onSurface.withOpacity(0.7));
          }),
        height: 60,
        elevation: 1, // subtle elevation
      ));
  }
}