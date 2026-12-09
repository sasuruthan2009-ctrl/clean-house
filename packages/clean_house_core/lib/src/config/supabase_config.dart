/// Environment-backed Supabase configuration without hardcoded secrets.
class SupabaseConfig {
  const SupabaseConfig({
    required this.url,
    required this.anonKey,
  });

  /// Reads Supabase configuration from `--dart-define` values.
  factory SupabaseConfig.fromEnvironment() {
    return const SupabaseConfig(
      url: String.fromEnvironment('SUPABASE_URL'),
      anonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
    );
  }

  final String url;
  final String anonKey;

  bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
