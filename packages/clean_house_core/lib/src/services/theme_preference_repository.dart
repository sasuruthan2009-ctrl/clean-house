import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and restores the user's [ThemeMode] preference.
abstract interface class ThemePreferenceRepository {
  ThemeMode loadThemeMode();
  Future<void> saveThemeMode(ThemeMode mode);
}

class SharedPreferencesThemePreferenceRepository
    implements ThemePreferenceRepository {
  SharedPreferencesThemePreferenceRepository(this._prefs);

  static const String storageKey = 'clean_house_theme_mode';

  final SharedPreferences _prefs;

  @override
  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(storageKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(storageKey, value);
  }
}

class InMemoryThemePreferenceRepository implements ThemePreferenceRepository {
  InMemoryThemePreferenceRepository([this._mode = ThemeMode.system]);

  ThemeMode _mode;

  @override
  ThemeMode loadThemeMode() => _mode;

  @override
  Future<void> saveThemeMode(ThemeMode mode) async {
    _mode = mode;
  }
}
