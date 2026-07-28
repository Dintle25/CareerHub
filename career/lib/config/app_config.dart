// Values come from --dart-define-from-file=config.dev.json (or
// config.prod.json), resolved at COMPILE time - not read from a file at
// runtime, not an environment variable lookup at launch. Each becomes a
// constant baked directly into the compiled app (see Part 1, Question 1).
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000/api',
  );

  static const String environment = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'dev',
  );

  static const bool enableCrashReporting = bool.fromEnvironment(
    'ENABLE_CRASH_REPORTING',
  );

  static bool get isProduction => environment == 'prod';
}