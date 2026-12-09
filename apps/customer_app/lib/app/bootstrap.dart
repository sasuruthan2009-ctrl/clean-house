import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/authentication/data/guest_session_repository.dart';
import '../features/authentication/domain/auth_provider.dart';
import '../features/cart/data/cart_storage_repository.dart';
import '../features/cart/domain/cart_provider.dart';
import '../features/settings/domain/theme_provider.dart';
import 'app.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  final envConfig = EnvironmentConfig.fromEnvironment();
  final supabaseConfig = SupabaseConfig.fromEnvironment();
  final prefs = await SharedPreferences.getInstance();

  AppLogger.info(
    'Bootstrapping Clean House Customer App (${envConfig.environment.name})',
    tag: 'Bootstrap',
  );

  if (supabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: supabaseConfig.url,
      publishableKey: supabaseConfig.anonKey,
    );
    AppLogger.info('Supabase client initialized.', tag: 'Bootstrap');
  } else {
    AppLogger.warning(
      'Supabase not configured (SUPABASE_URL / SUPABASE_ANON_KEY missing). '
      'Running in offline/unconfigured mode.',
      tag: 'Bootstrap',
    );
  }

  runApp(
    ProviderScope(
      overrides: [
        themePreferenceRepositoryProvider.overrideWithValue(
          SharedPreferencesThemePreferenceRepository(prefs),
        ),
        guestSessionRepositoryProvider.overrideWithValue(
          SharedPreferencesGuestSessionRepository(prefs),
        ),
        cartStorageRepositoryProvider.overrideWithValue(
          SharedPreferencesCartStorageRepository(prefs),
        ),
      ],
      child: const CleanHouseCustomerApp(),
    ),
  );
}
