import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_strava_api/flutter_strava_api.dart';
import 'package:stack_trace/stack_trace.dart' as stack_trace;
import 'package:zwiftdataviewer/di/providers/strava_client_provider.dart';
import 'package:zwiftdataviewer/presentation/navigation/app_router.dart';
import 'package:zwiftdataviewer/providers/connectivity_provider.dart';
import 'package:zwiftdataviewer/utils/database/database_init.dart';
import 'package:zwiftdataviewer/utils/theme.dart';

import 'config/app_config.dart';
import 'secrets.dart';

Future<void> main() async {
  FlutterError.demangleStackTrace = (StackTrace stack) {
    if (stack is stack_trace.Trace) return stack.vmTrace;
    if (stack is stack_trace.Chain) return stack.toTrace().vmTrace;
    return stack;
  };
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize and validate configuration
  try {
    await AppConfig.initialize();
  } catch (e) {
    if (kDebugMode) {
      print('Configuration error: $e');
    }
    // Configuration error will be displayed in debug console
    // In production, you might want to show an error screen
  }

  // Initialize database
  try {
    await DatabaseInit.initialize();
    if (kDebugMode) {
      print('Database initialized successfully');

      // Check database status
      final status = await DatabaseInit.checkDatabaseStatus();
      print('Database status:');
      print('- File exists: ${status['file_exists']}');
      print('- File size: ${status['file_size']} bytes');

      if (status['file_exists']) {
        print('- Version: ${status['version']['version']}');
        print('- Last updated: ${status['version']['last_updated']}');
        print('- Tables: ${status['tables'].join(', ')}');
        print('- Row counts:');
        final counts = status['row_counts'] as Map<String, int>;
        counts.forEach((table, count) {
          if (kDebugMode) {
            print('  - $table: $count rows');
          }
        });
      }
    }
  } catch (e) {
    if (kDebugMode) {
      print('Error initializing database: $e');
    }
    // Continue even if database initialization fails
  }

  // Initialize StravaClient
  StravaClient? client;
  try {
    client = await createStravaClient(
      enableDebugLogging: kDebugMode,
    );

    // Note: v1.0.0 API uses SharedPreferences for token storage by default
    // Custom secure storage migration happens separately via TokenMigrationService

    // Attempt authentication with stored token or full OAuth flow
    if (kDebugMode) {
      print('Attempting Strava authentication...');
    }

    final authResult = await client.auth.authenticate(
      scope: 'activity:write,activity:read_all,profile:read_all',
      prompt: 'auto',
    );

    authResult.fold(
      (token) {
        if (kDebugMode) {
          print('✓ Successfully authenticated with Strava');
          print('  Token expires at: ${token.expiresAt}');
        }
      },
      (error) {
        if (kDebugMode) {
          print('⚠ Authentication failed: ${error.message}');
          print('  Authentication will be required in the app.');
        }
      },
    );
  } catch (e) {
    if (kDebugMode) {
      print('⚠ Failed to initialize Strava client: $e');
      print('  Check your internet connection and Strava API credentials');
      print('  The app will continue and handle authentication in the UI');
    }
  }

  // Initialize the app with ProviderScope and GoRouter
  runApp(
    ProviderScope(
      overrides: [
        if (client != null) stravaClientProvider.overrideWithValue(client),
      ],
      child: const ZwiftDataViewerApp(),
    ),
  );
}

/// Main application widget using GoRouter for navigation
class ZwiftDataViewerApp extends ConsumerWidget {
  const ZwiftDataViewerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);

    // Initialize the connectivity provider early
    ref.read(connectivityProvider.notifier);

    return MaterialApp.router(
      title: 'Zwift Data Viewer',
      theme: ThemeData(useMaterial3: true, colorScheme: lightColorScheme),
      routerConfig: router,
    );
  }
}
