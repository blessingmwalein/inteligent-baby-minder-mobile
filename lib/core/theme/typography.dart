import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  AppTypography._();

  static TextTheme buildTextTheme(Color onSurface) {
    final body = GoogleFonts.sourceSans3TextTheme();
    final display = GoogleFonts.playfairDisplayTextTheme();

    return TextTheme(
      displayLarge: display.displayLarge?.copyWith(
        fontSize: 48, fontWeight: FontWeight.w700, color: onSurface, height: 1.1,
      ),
      displayMedium: display.displayMedium?.copyWith(
        fontSize: 36, fontWeight: FontWeight.w700, color: onSurface, height: 1.15,
      ),
      displaySmall: display.displaySmall?.copyWith(
        fontSize: 28, fontWeight: FontWeight.w600, color: onSurface, height: 1.2,
      ),
      headlineLarge: display.headlineLarge?.copyWith(
        fontSize: 24, fontWeight: FontWeight.w600, color: onSurface, height: 1.25,
      ),
      headlineMedium: display.headlineMedium?.copyWith(
        fontSize: 20, fontWeight: FontWeight.w600, color: onSurface, height: 1.3,
      ),
      headlineSmall: display.headlineSmall?.copyWith(
        fontSize: 18, fontWeight: FontWeight.w600, color: onSurface, height: 1.3,
      ),
      titleLarge: body.titleLarge?.copyWith(
        fontSize: 17, fontWeight: FontWeight.w600, color: onSurface,
      ),
      titleMedium: body.titleMedium?.copyWith(
        fontSize: 15, fontWeight: FontWeight.w600, color: onSurface,
      ),
      titleSmall: body.titleSmall?.copyWith(
        fontSize: 13, fontWeight: FontWeight.w600, color: onSurface,
      ),
      bodyLarge: body.bodyLarge?.copyWith(
        fontSize: 16, height: 1.5, color: onSurface,
      ),
      bodyMedium: body.bodyMedium?.copyWith(
        fontSize: 14, height: 1.5, color: onSurface,
      ),
      bodySmall: body.bodySmall?.copyWith(
        fontSize: 12, height: 1.4, color: onSurface.withValues(alpha: 0.8),
      ),
      labelLarge: body.labelLarge?.copyWith(
        fontSize: 14, fontWeight: FontWeight.w600, color: onSurface,
      ),
      labelMedium: body.labelMedium?.copyWith(
        fontSize: 12, fontWeight: FontWeight.w600, color: onSurface,
      ),
      labelSmall: body.labelSmall?.copyWith(
        fontSize: 11, fontWeight: FontWeight.w500, color: onSurface.withValues(alpha: 0.7),
      ),
    );
  }
}
