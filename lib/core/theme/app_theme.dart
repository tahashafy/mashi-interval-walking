import 'package:flutter/material.dart';

class AppTheme {
  // Phase High-Contrast Colors
  static const Color fastWalkLight = Color(0xFFE65100); // Vivid Deep Orange
  static const Color fastWalkAccent = Color(0xFFFF3D00); // High-Visibility Red-Orange
  static const Color slowWalkColor = Color(0xFF00796B); // Deep Teal
  static const Color warmupColor = Color(0xFF1565C0); // Clear Blue
  static const Color cooldownColor = Color(0xFF2E7D32); // Calming Green
  static const Color completedColor = Color(0xFF6A1B9A); // Rich Purple

  static ThemeData lightTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF00695C),
      onPrimary: Colors.white,
      secondary: Color(0xFFE65100),
      onSecondary: Colors.white,
      error: Color(0xFFC62828),
      onError: Colors.white,
      surface: Color(0xFFF5F7F8),
      onSurface: Color(0xFF111417),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF5F7F8),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF111417),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: Color(0xFF111417),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFF00695C).withOpacity(0.15),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF26A69A),
      onPrimary: Color(0xFF00201C),
      secondary: Color(0xFFFF7043),
      onSecondary: Color(0xFF260A00),
      error: Color(0xFFEF5350),
      onError: Colors.black,
      surface: Color(0xFF121518),
      onSurface: Color(0xFFF5F7F9),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFF0D1013),
      cardTheme: CardTheme(
        color: const Color(0xFF1A1F24),
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF14181C),
        foregroundColor: Color(0xFFF5F7F9),
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: Color(0xFFF5F7F9),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF14181C),
        indicatorColor: const Color(0xFF26A69A).withOpacity(0.22),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
