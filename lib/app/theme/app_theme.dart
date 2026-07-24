import 'package:flutter/material.dart';

import 'app_tokens.dart';

abstract final class AppTheme {
  static final ThemeData light = _buildLightTheme();

  static ThemeData _buildLightTheme() {
    const seedColor = Color(0xFF1E63E9);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      secondary: const Color(0xFFFFB020),
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: const Color(0xFFF4F8FF),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: const OutlineInputBorder(borderRadius: AppRadius.medium),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadius.medium,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.medium,
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.medium,
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.medium,
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
        contentPadding: AppSpacing.panel,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF1764E8),
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFF4F66A0),
          disabledForegroundColor: Colors.white,
          minimumSize: const Size.fromHeight(48),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.medium),
        ),
      ),
      cardTheme: const CardTheme(
        margin: EdgeInsets.zero,
        elevation: 2,
        shadowColor: Color(0x1A1E3A5F),
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.medium),
      ),
    );
  }
}
