import 'package:flutter/foundation.dart';
import '../secrets.dart';

/// Application configuration validation
///
/// Validates that required credentials are configured before app startup.
/// Warns about optional features that are not configured.
class AppConfig {
  static bool _initialized = false;

  /// Initialize and validate application configuration
  static Future<void> initialize() async {
    if (_initialized) return;

    await Secrets.initialize();
    _validateStravaConfig();
    _checkOptionalConfig();

    _initialized = true;
  }

  /// Validates that required Strava API credentials are configured
  static void _validateStravaConfig() {
    if (Secrets.clientId == 'YOUR_STRAVA_CLIENT_ID' ||
        Secrets.clientSecret == 'YOUR_STRAVA_CLIENT_SECRET') {
      throw ConfigurationException(
        'Strava API credentials not configured!\n\n'
        'Steps:\n'
        '1. Copy lib/secrets.dart.example to lib/secrets.dart\n'
        '2. Get credentials from https://www.strava.com/settings/api\n'
        '3. Update lib/secrets.dart with your values\n\n'
        'See docs/setup/CREDENTIALS_SETUP.md for detailed instructions.',
      );
    }
  }

  /// Checks optional configuration and warns if not set
  static void _checkOptionalConfig() {
    if (Secrets.googleMapsApiKey == 'YOUR_GOOGLE_MAPS_API_KEY') {
      if (kDebugMode) {
        print('⚠️  Google Maps not configured - map visualizations disabled');
        print('   See docs/setup/CREDENTIALS_SETUP.md for setup instructions');
      }
    }

    if (GeminiConfig.apiKey == 'YOUR_GEMINI_API_KEY') {
      if (kDebugMode) {
        print('⚠️  Gemini AI not configured - AI recommendations disabled');
        print('   See docs/features/ai-integration.md for setup instructions');
      }
    }
  }

  /// Check if Google Maps is configured
  static bool get hasGoogleMaps =>
      Secrets.googleMapsApiKey != 'YOUR_GOOGLE_MAPS_API_KEY';

  /// Check if Gemini AI is configured
  static bool get hasGeminiAI => GeminiConfig.apiKey != 'YOUR_GEMINI_API_KEY';
}

/// Exception thrown when required configuration is missing
class ConfigurationException implements Exception {
  final String message;

  ConfigurationException(this.message);

  @override
  String toString() => 'ConfigurationException: $message';
}
