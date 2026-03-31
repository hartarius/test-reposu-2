import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment configuration
/// Replace these values with your actual Supabase credentials
class EnvConfig {
  // Supabase
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://mrgwhaxsepisnukwzidp.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1yZ3doYXhzZXBpc251a3d6aWRwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ3MjQ3MDEsImV4cCI6MjA5MDMwMDcwMX0.z7BYGRXska3iAZlf-tm46pg7cskW7AiNOrDwXUp2nU8',
  );

  // Gemini API Key (Loads from .env first, falls back to environment variable)
  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY'] ?? const String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  // API endpoints
  static const String geminiProxyEndpoint = 'gemini-proxy';

  // Feature flags
  static const bool enableAnalytics = bool.fromEnvironment(
    'ENABLE_ANALYTICS',
    defaultValue: true,
  );

  static const bool enableCrashlytics = bool.fromEnvironment(
    'ENABLE_CRASHLYTICS',
    defaultValue: true,
  );

  // App config
  static const int fairsPageSize = 20;
  static const int searchDebounceMs = 300;
  static const int cacheExpirationHours = 24;
}
