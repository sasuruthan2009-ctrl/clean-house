import 'package:flutter/material.dart';

/// Color tokens extracted from the Stitch Clean House design system.
abstract final class ChColors {
  // Light palette
  static const Color lightPrimary = Color(0xFF181818);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFF313030);
  static const Color lightOnPrimaryContainer = Color(0xFFFFFFFF);
  static const Color lightSecondary = Color(0xFF5F5E5E);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFFE5E2E1);
  static const Color lightOnSecondaryContainer = Color(0xFF1C1B1B);
  static const Color lightError = Color(0xFFBA1A1A);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightOnBackground = Color(0xFF1C1B1B);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightOnSurface = Color(0xFF1C1B1B);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFF7F7F7);
  static const Color lightSurfaceContainer = Color(0xFFF3F3F3);
  static const Color lightSurfaceContainerHigh = Color(0xFFEBEBEB);
  static const Color lightOnSurfaceVariant = Color(0xFF5F5E5E);
  static const Color lightOutline = Color(0xFF747878);
  static const Color lightOutlineVariant = Color(0xFFE5E2E1);
  static const Color lightScrim = Color(0xFF000000);

  // Dark palette
  static const Color darkPrimary = Color(0xFFE5E2E1);
  static const Color darkOnPrimary = Color(0xFF181818);
  static const Color darkPrimaryContainer = Color(0xFF313030);
  static const Color darkOnPrimaryContainer = Color(0xFFFFFFFF);
  static const Color darkSecondary = Color(0xFFC9C6C5);
  static const Color darkOnSecondary = Color(0xFF1C1B1B);
  static const Color darkSecondaryContainer = Color(0xFF474646);
  static const Color darkOnSecondaryContainer = Color(0xFFE5E2E1);
  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkOnError = Color(0xFF690005);
  static const Color darkBackground = Color(0xFF141313);
  static const Color darkOnBackground = Color(0xFFE5E2E1);
  static const Color darkSurface = Color(0xFF141313);
  static const Color darkOnSurface = Color(0xFFE5E2E1);
  static const Color darkSurfaceContainerLowest = Color(0xFF0E0E0E);
  static const Color darkSurfaceContainerLow = Color(0xFF1C1B1B);
  static const Color darkSurfaceContainer = Color(0xFF242323);
  static const Color darkSurfaceContainerHigh = Color(0xFF2E2D2D);
  static const Color darkOnSurfaceVariant = Color(0xFFC4C7C7);
  static const Color darkOutline = Color(0xFF8E9192);
  static const Color darkOutlineVariant = Color(0xFF444748);
  static const Color darkScrim = Color(0xFF000000);

  // Password strength semantic tokens
  static const Color strengthWeak = Color(0xFFE05252);
  static const Color strengthMedium = Color(0xFFE99A42);
  static const Color strengthStrong = Color(0xFF39865A);
  static const Color strengthInactiveDark = Color(0xFF363636);

  // Worker Stitch editorial & duty-status tokens
  static const Color lightIvory = Color(0xFFFAF8F5);
  static const Color lightSage = Color(0xFF4D6B57);
  static const Color lightOnSage = Color(0xFFFFFFFF);
  static const Color lightSageContainer = Color(0xFFEAF0EC);
  static const Color lightOnSageContainer = Color(0xFF24382B);

  static const Color darkSage = Color(0xFF8FA896);
  static const Color darkOnSage = Color(0xFF141313);
  static const Color darkSageContainer = Color(0xFF222D26);
  static const Color darkOnSageContainer = Color(0xFFCFE0D4);

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: lightPrimary,
    onPrimary: lightOnPrimary,
    primaryContainer: lightPrimaryContainer,
    onPrimaryContainer: lightOnPrimaryContainer,
    secondary: lightSecondary,
    onSecondary: lightOnSecondary,
    secondaryContainer: lightSecondaryContainer,
    onSecondaryContainer: lightOnSecondaryContainer,
    error: lightError,
    onError: lightOnError,
    surface: lightSurface,
    onSurface: lightOnSurface,
    surfaceContainerLowest: lightSurfaceContainerLowest,
    surfaceContainerLow: lightSurfaceContainerLow,
    surfaceContainer: lightSurfaceContainer,
    surfaceContainerHigh: lightSurfaceContainerHigh,
    onSurfaceVariant: lightOnSurfaceVariant,
    outline: lightOutline,
    outlineVariant: lightOutlineVariant,
    scrim: lightScrim,
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: darkPrimary,
    onPrimary: darkOnPrimary,
    primaryContainer: darkPrimaryContainer,
    onPrimaryContainer: darkOnPrimaryContainer,
    secondary: darkSecondary,
    onSecondary: darkOnSecondary,
    secondaryContainer: darkSecondaryContainer,
    onSecondaryContainer: darkOnSecondaryContainer,
    error: darkError,
    onError: darkOnError,
    surface: darkSurface,
    onSurface: darkOnSurface,
    surfaceContainerLowest: darkSurfaceContainerLowest,
    surfaceContainerLow: darkSurfaceContainerLow,
    surfaceContainer: darkSurfaceContainer,
    surfaceContainerHigh: darkSurfaceContainerHigh,
    onSurfaceVariant: darkOnSurfaceVariant,
    outline: darkOutline,
    outlineVariant: darkOutlineVariant,
    scrim: darkScrim,
  );
}
