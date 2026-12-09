import 'package:clean_house_core/clean_house_core.dart';
import 'package:clean_house_design_system/clean_house_design_system.dart';
import 'package:customer_app/app/app.dart';
import 'package:customer_app/features/authentication/data/guest_session_repository.dart';
import 'package:customer_app/features/authentication/domain/auth_provider.dart';
import 'package:customer_app/features/settings/domain/theme_provider.dart';
import 'package:customer_app/features/settings/presentation/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('Theme preference persists and restores across restarts', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs1 = await SharedPreferences.getInstance();
    final repo1 = SharedPreferencesThemePreferenceRepository(prefs1);

    expect(repo1.loadThemeMode(), ThemeMode.system);
    await repo1.saveThemeMode(ThemeMode.dark);

    final prefs2 = await SharedPreferences.getInstance();
    final repo2 = SharedPreferencesThemePreferenceRepository(prefs2);
    expect(repo2.loadThemeMode(), ThemeMode.dark);
  });

  testWidgets('SettingsPage switches between Light, Dark, and System Default',
      (tester) async {
    final repo = InMemoryThemePreferenceRepository(ThemeMode.system);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [themePreferenceRepositoryProvider.overrideWithValue(repo)],
        child: Consumer(
          builder: (context, ref, _) {
            final mode = ref.watch(themeModeProvider);
            return MaterialApp(
              theme: ChTheme.light(),
              darkTheme: ChTheme.dark(),
              themeMode: mode,
              home: const SettingsPage(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(repo.loadThemeMode(), ThemeMode.dark);
    expect(
      Theme.of(tester.element(find.byType(SettingsPage))).brightness,
      Brightness.dark,
    );

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(repo.loadThemeMode(), ThemeMode.light);
    expect(
      Theme.of(tester.element(find.byType(SettingsPage))).brightness,
      Brightness.light,
    );
  });

  testWidgets('System ThemeMode follows OS brightness', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themePreferenceRepositoryProvider.overrideWithValue(
            InMemoryThemePreferenceRepository(ThemeMode.system),
          ),
          guestSessionRepositoryProvider.overrideWithValue(
            InMemoryGuestSessionRepository(true),
          ),
        ],
        child: const CleanHouseCustomerApp(),
      ),
    );
    await tester.pumpAndSettle();

    final ctx = tester.element(find.text('Service Categories'));
    expect(Theme.of(ctx).brightness, Brightness.dark);
  });
}
