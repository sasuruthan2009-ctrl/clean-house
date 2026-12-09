import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/settings/domain/admin_theme_provider.dart';
import 'app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final envConfig = EnvironmentConfig.fromEnvironment();
  final supabaseConfig = SupabaseConfig.fromEnvironment();
  final prefs = await SharedPreferences.getInstance();

  AppLogger.info(
    'Bootstrapping Clean House Admin Web (${envConfig.environment.name})',
    tag: 'AdminBootstrap',
  );

  if (supabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: supabaseConfig.url,
      publishableKey: supabaseConfig.anonKey,
    );
    AppLogger.info('Supabase client initialized.', tag: 'AdminBootstrap');
  } else {
    AppLogger.warning(
      'Supabase not configured (SUPABASE_URL / SUPABASE_ANON_KEY missing). '
      'Admin auth and live data remain disabled until configured.',
      tag: 'AdminBootstrap',
    );
  }

  runApp(
    ProviderScope(
      overrides: [
        adminThemePreferenceRepositoryProvider.overrideWithValue(
          SharedPreferencesThemePreferenceRepository(prefs),
        ),
      ],
      child: const CleanHouseAdminApp(),
    ),
  );
}
