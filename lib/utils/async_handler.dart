import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:zwiftdataviewer/services/snackbar_service.dart';

/// Utility class for handling async operations with consistent error handling and user feedback
///
/// Wraps async operations with loading indicators, success messages, and error handling
/// to provide a consistent user experience across the app.
class AsyncHandler {
  /// Executes an async operation with automatic loading, success, and error handling
  ///
  /// Shows a loading snackbar, executes the operation, and displays either a success
  /// or error message based on the result.
  ///
  /// Returns the result of the operation, or null if it fails.
  ///
  /// Example:
  /// ```dart
  /// await AsyncHandler.execute(
  ///   context: context,
  ///   operation: () => api.refreshData(),
  ///   loadingMessage: 'Refreshing data...',
  ///   successMessage: 'Data refreshed successfully',
  ///   errorPrefix: 'Failed to refresh data',
  /// );
  /// ```
  static Future<T?> execute<T>({
    required BuildContext context,
    required Future<T> Function() operation,
    required String loadingMessage,
    required String successMessage,
    String? errorPrefix,
  }) async {
    try {
      // Show loading indicator
      SnackbarService.showLoading(context, loadingMessage);

      // Execute the operation
      final result = await operation();

      // Show success message
      if (context.mounted) {
        SnackbarService.showSuccess(context, successMessage);
      }

      return result;
    } catch (e) {
      if (kDebugMode) {
        print('${errorPrefix ?? 'Operation failed'}: $e');
      }

      if (context.mounted) {
        final errorMessage =
            errorPrefix != null ? '$errorPrefix: $e' : e.toString();
        SnackbarService.showError(context, errorMessage);
      }

      return null;
    }
  }

  /// Executes an async operation with error handling but no success message
  ///
  /// Useful for operations where success is implicit or where you want to handle
  /// success feedback separately.
  static Future<T?> executeSilent<T>({
    required BuildContext context,
    required Future<T> Function() operation,
    String? errorPrefix,
  }) async {
    try {
      return await operation();
    } catch (e) {
      if (kDebugMode) {
        print('${errorPrefix ?? 'Operation failed'}: $e');
      }

      if (context.mounted) {
        final errorMessage =
            errorPrefix != null ? '$errorPrefix: $e' : e.toString();
        SnackbarService.showError(context, errorMessage);
      }

      return null;
    }
  }

  /// Executes an async operation with a custom error handler
  ///
  /// Allows you to provide custom error handling logic while still getting
  /// automatic debug logging.
  static Future<T?> executeWithCustomError<T>({
    required Future<T> Function() operation,
    required void Function(Object error) onError,
  }) async {
    try {
      return await operation();
    } catch (e) {
      if (kDebugMode) {
        print('Operation failed: $e');
      }
      onError(e);
      return null;
    }
  }
}
