/// Environment configuration.
/// استبدل القيم دي بقيم Supabase project بتاعك.
class AppConfig {
  AppConfig._();

  // Supabase
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  // Optional: Analytics / Crashlytics
  static const bool enableCrashlytics = false;
  static const bool enableAnalytics = false;

  // Feature flags
  static const bool enableOfflineMode = true;
  static const bool enableBiometric = true;
  static const bool enable2FA = false; // للمطور

  // Build flavor
  static const bool isProduction = false;
}