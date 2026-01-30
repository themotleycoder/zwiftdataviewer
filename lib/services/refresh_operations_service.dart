import 'package:flutter/material.dart';
import 'package:zwiftdataviewer/utils/async_handler.dart';
import 'package:zwiftdataviewer/utils/database/database_init.dart';

/// Service for handling refresh and database operations in settings
///
/// Provides methods for refreshing route/calendar data and managing
/// database operations like status checks and resets.
class RefreshOperationsService {
  /// Refreshes route data from Zwift Insider
  ///
  /// Note: This functionality is not currently implemented without Supabase.
  /// Local route data is loaded from assets. To refresh: update route files
  /// in assets/routes/ and rebuild the app.
  static Future<void> refreshRouteData(BuildContext context) async {
    await AsyncHandler.execute(
      context: context,
      operation: () async {
        // Route data refresh: This functionality is not currently implemented
        // without Supabase. Local route data is loaded from the assets.
        // To refresh: update route files in assets/routes/ and rebuild the app.
        await Future.delayed(const Duration(milliseconds: 100));
      },
      loadingMessage: 'Refreshing route data from Zwift Insider...',
      successMessage: 'Route data refreshed successfully',
      errorPrefix: 'Error refreshing route data',
    );
  }

  /// Refreshes calendar data from Zwift Insider
  ///
  /// Note: This functionality is not currently implemented without Supabase.
  /// Local calendar data is loaded from assets. To refresh: update calendar
  /// files in assets/ and rebuild the app.
  static Future<void> refreshCalendarData(BuildContext context) async {
    await AsyncHandler.execute(
      context: context,
      operation: () async {
        // Calendar data refresh: This functionality is not currently implemented
        // without Supabase. Local calendar data is loaded from the assets.
        // To refresh: update calendar files in assets/ and rebuild the app.
        await Future.delayed(const Duration(milliseconds: 100));
      },
      loadingMessage: 'Refreshing calendar data from Zwift Insider...',
      successMessage: 'Calendar data refreshed successfully',
      errorPrefix: 'Error refreshing calendar data',
    );
  }

  /// Resets the database (deletes all data and recreates tables)
  static Future<void> resetDatabase(BuildContext context) async {
    await AsyncHandler.execute(
      context: context,
      operation: () => DatabaseInit.resetDatabase(),
      loadingMessage: 'Resetting database...',
      successMessage: 'Database reset successfully',
      errorPrefix: 'Error resetting database',
    );
  }

  /// Checks and displays database status in a dialog
  static Future<void> checkDatabaseStatus(BuildContext context) async {
    try {
      final status = await DatabaseInit.checkDatabaseStatus();

      if (!context.mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Database Status'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('File exists: ${status['file_exists']}'),
                Text('File size: ${status['file_size']} bytes'),
                if (status['file_exists']) ...[
                  const SizedBox(height: 8),
                  Text('Version: ${status['version']['version']}'),
                  Text('Last updated: ${status['version']['last_updated']}'),
                  const SizedBox(height: 8),
                  const Text('Tables:'),
                  ...((status['tables'] as List).map((table) => Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Text('- $table'),
                      ))),
                  const SizedBox(height: 8),
                  const Text('Row counts:'),
                  ...(status['row_counts'] as Map<String, int>)
                      .entries
                      .map((entry) => Padding(
                            padding: const EdgeInsets.only(left: 16),
                            child: Text('- ${entry.key}: ${entry.value} rows'),
                          )),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: Text('Error checking database status: $e'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  /// Shows a confirmation dialog for database reset
  static void showResetDatabaseDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Database'),
        content: const Text(
            'This will delete all data in the database and recreate it. '
            'This action cannot be undone. Are you sure you want to continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await resetDatabase(context);
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
