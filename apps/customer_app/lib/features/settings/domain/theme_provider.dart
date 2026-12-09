import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Overridden in `bootstrap.dart` with [SharedPreferencesThemePreferenceRepository].
final themePreferenceRepositoryProvider = Provider<ThemePreferenceRepository>(
  (ref) => InMemoryThemePreferenceRepository(),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref.watch(themePreferenceRepositoryProvider).loadThemeMode();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state == mode) return;
    state = mode;
    await ref.read(themePreferenceRepositoryProvider).saveThemeMode(mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
