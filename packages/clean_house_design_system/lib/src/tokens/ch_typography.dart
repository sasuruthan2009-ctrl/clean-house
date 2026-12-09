import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography scale extracted from the Stitch Clean House design system.
///
/// Display & Headline: Spline Sans
/// Title, Body & Label: Plus Jakarta Sans
/// Monospace: Geist Mono
abstract final class ChTypography {
  static TextStyle displayLarge({Color? color}) => GoogleFonts.splineSans(
        fontSize: 36,
        height: 42 / 36,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle displayLargeMobile({Color? color}) => GoogleFonts.splineSans(
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.4,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle headlineLarge({Color? color}) => GoogleFonts.splineSans(
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.3,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle headlineMedium({Color? color}) => GoogleFonts.splineSans(
        fontSize: 22,
        height: 28 / 22,
        letterSpacing: -0.2,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle headlineSmall({Color? color}) => GoogleFonts.splineSans(
        fontSize: 18,
        height: 24 / 18,
        letterSpacing: -0.1,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle titleLarge({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 18,
        height: 24 / 18,
        letterSpacing: -0.1,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle titleMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 16,
        height: 22 / 16,
        letterSpacing: 0,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle titleSmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 20 / 14,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle bodyLarge({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 15,
        height: 22 / 15,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle bodyMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        height: 18 / 13,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle bodySmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle labelLarge({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 13,
        height: 17 / 13,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle labelMedium({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 12,
        height: 15 / 12,
        letterSpacing: 0,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle labelSmall({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 11,
        height: 14 / 11,
        letterSpacing: 0.2,
        fontWeight: FontWeight.w500,
        color: color,
      );

  static TextStyle monoSmall({Color? color}) => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextTheme textTheme(ColorScheme scheme) => TextTheme(
        displayLarge: displayLarge(color: scheme.onSurface),
        headlineLarge: headlineLarge(color: scheme.onSurface),
        headlineMedium: headlineMedium(color: scheme.onSurface),
        headlineSmall: headlineSmall(color: scheme.onSurface),
        titleLarge: titleLarge(color: scheme.onSurface),
        titleMedium: titleMedium(color: scheme.onSurface),
        titleSmall: titleSmall(color: scheme.onSurface),
        bodyLarge: bodyLarge(color: scheme.onSurface),
        bodyMedium: bodyMedium(color: scheme.onSurfaceVariant),
        bodySmall: bodySmall(color: scheme.onSurfaceVariant),
        labelLarge: labelLarge(color: scheme.onSurface),
        labelMedium: labelMedium(color: scheme.onSurfaceVariant),
        labelSmall: labelSmall(color: scheme.onSurfaceVariant),
      );
}
