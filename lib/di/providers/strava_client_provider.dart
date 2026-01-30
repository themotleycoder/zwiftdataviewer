import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_strava_api/flutter_strava_api.dart';
import 'package:zwiftdataviewer/secrets.dart';

/// Provider for the StravaClient instance
///
/// This is the main entry point for all Strava API interactions.
/// The client is initialized with credentials from secrets.dart.
final stravaClientProvider = Provider<StravaClient>((ref) {
  throw UnimplementedError(
    'StravaClient must be initialized in main() and overridden with ProviderScope',
  );
});

/// Helper to create StravaClient instance
Future<StravaClient> createStravaClient({
  required bool enableDebugLogging,
}) async {
  return await StravaClient.create(
    clientId: clientId,
    clientSecret: clientSecret,
    enableDebugLogging: enableDebugLogging,
  );
}

/// Provider for checking if we're in debug mode
final isDebugModeProvider = Provider<bool>((ref) {
  // This will be overridden in main()
  return false;
});
