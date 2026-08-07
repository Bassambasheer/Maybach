import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color _seedColor = Color(0xFFD4AF37); // Warm Gold
  
  // Dark Theme Colors
  static const Color _darkSurface = Color(0xFF141414);
  static const Color _darkBg = Color(0xFF0A0A0A);
  
  // Light Theme Colors
  static const Color _lightSurface = Color(0xFFFFFFFF);
  static const Color _lightBg = Color(0xFFF8F6F0); // Premium cream/off-white

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
      surface: _darkSurface,
      background: _darkBg,
      primary: _seedColor,
      onPrimary: Colors.black,
      secondary: const Color(0xFFC0C0C0), // Silver
    );

    return _buildTheme(colorScheme, _darkBg, _darkSurface, Brightness.dark);
  }

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
      surface: _lightSurface,
      background: _lightBg,
      primary: _seedColor,
      onPrimary: Colors.white,
      secondary: const Color(0xFF8B8B8B),
    );

    return _buildTheme(colorScheme, _lightBg, _lightSurface, Brightness.light);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme, Color bgColor, Color surfaceColor, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bgColor,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: _seedColor.withValues(alpha: 0.2),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      textTheme: GoogleFonts.interTextTheme(
        isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
      ).copyWith(
        headlineMedium: GoogleFonts.outfit(fontWeight: FontWeight.w300),
        titleLarge: GoogleFonts.outfit(fontWeight: FontWeight.w400, letterSpacing: 1.2),
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
          ),
        ),
        elevation: 0,
        color: surfaceColor.withValues(alpha: 0.6), // Glassmorphic base
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          backgroundColor: _seedColor,
          foregroundColor: isDark ? Colors.black : Colors.white,
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600, letterSpacing: 0.5),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _seedColor),
        ),
        filled: true,
        fillColor: surfaceColor,
      ),
    );
  }
}
