/// Supported runtime environments for Clean House applications.
enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment fromString(String value) {
    return switch (value.toLowerCase()) {
      'staging' => AppEnvironment.staging,
      'production' || 'prod' => AppEnvironment.production,
      _ => AppEnvironment.development,
    };
  }
}

/// Environment configuration read from `--dart-define` values.
class EnvironmentConfig {
  const EnvironmentConfig({
    required this.environment,
  });

  factory EnvironmentConfig.fromEnvironment() {
    const raw = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );
    return EnvironmentConfig(
      environment: AppEnvironment.fromString(raw),
    );
  }

  final AppEnvironment environment;

  bool get isProduction => environment == AppEnvironment.production;
}
