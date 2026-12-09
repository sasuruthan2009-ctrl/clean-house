import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final adminThemePreferenceRepositoryProvider =
    Provider<ThemePreferenceRepository>(
  (ref) => InMemoryThemePreferenceRepository(),
);

class AdminThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    return ref.watch(adminThemePreferenceRepositoryProvider).loadThemeMode();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (state == mode) return;
    state = mode;
    await ref.read(adminThemePreferenceRepositoryProvider).saveThemeMode(mode);
  }
}

final adminThemeModeProvider =
    NotifierProvider<AdminThemeModeNotifier, ThemeMode>(
  AdminThemeModeNotifier.new,
);
