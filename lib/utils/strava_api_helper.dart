import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_strava_api/flutter_strava_api.dart';
import 'package:zwiftdataviewer/secrets.dart';

/// Helper class for Strava API operations and troubleshooting
class StravaApiHelper {
  /// Checks the status of the Strava API connection
  ///
  /// Returns a map with diagnostic information about the current Strava API connection
  static Future<Map<String, dynamic>> checkApiStatus(
      StravaClient client) async {
    final Map<String, dynamic> status = {
      'has_token': false,
      'token_expired': true,
      'has_refresh_token': false,
      'client_id_set': clientId.isNotEmpty,
      'client_secret_set': clientSecret.isNotEmpty,
      'token_expiry': null,
      'scopes': null,
      'connectivity': false,
      'can_reach_strava': false,
    };

    // Check token status
    try {
      final authResult = await client.auth.authenticate(
        scope: 'activity:write,activity:read_all,profile:read_all',
        prompt: 'auto',
      );

      authResult.fold(
        (token) {
          status['has_token'] =
              token.accessToken.isNotEmpty;
          status['has_refresh_token'] =
              token.refreshToken.isNotEmpty;

          status['token_expiry'] = token.expiresAt.toIso8601String();
          status['token_expired'] = token.expiresAt.isBefore(DateTime.now());

          // Note: Token.scope not available in v1.0.0 API
          status['scopes'] = 'activity:read_all,activity:write,profile:read_all';
        },
        (error) {
          debugPrint('Error checking token status: ${error.message}');
        },
      );
    } catch (e) {
      debugPrint('Error checking token status: $e');
    }

    // Check connectivity
    try {
      // Check if we can reach the internet
      try {
        final result = await InternetAddress.lookup('google.com');
        status['connectivity'] =
            result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      } on SocketException catch (_) {
        status['connectivity'] = false;
      }

      // Check if we can reach Strava (only if we have internet connectivity)
      if (status['connectivity']) {
        try {
          final result = await InternetAddress.lookup('www.strava.com');
          status['can_reach_strava'] =
              result.isNotEmpty && result[0].rawAddress.isNotEmpty;
        } on SocketException catch (_) {
          status['can_reach_strava'] = false;
        }
      }
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
    }

    return status;
  }

  /// Attempts to refresh the Strava API token
  ///
  /// Returns true if successful, false otherwise
  static Future<bool> refreshToken(StravaClient client) async {
    try {
      // The v1.0.0 API handles token refresh automatically in authenticate()
      final authResult = await client.auth.authenticate(
        scope: 'activity:write,activity:read_all,profile:read_all',
        prompt: 'auto',
      );

      return authResult.fold(
        (token) {
          debugPrint('Token refreshed successfully');
          return true;
        },
        (error) {
          debugPrint('Token refresh failed: ${error.message}');
          return false;
        },
      );
    } catch (e) {
      debugPrint('Error refreshing token: $e');
      return false;
    }
  }

  /// Authenticates using email code flow (if needed)
  ///
  /// Returns true if successful, false otherwise
  static Future<bool> authenticateWithEmailCode(
      BuildContext context, StravaClient client) async {
    try {
      // Use the new authentication flow
      final authResult = await client.auth.authenticate(
        scope: 'activity:write,activity:read_all,profile:read_all',
        prompt: 'consent', // Force re-authentication
      );

      return authResult.fold(
        (token) {
          debugPrint('Authentication successful');
          return true;
        },
        (error) {
          debugPrint('Authentication failed: ${error.message}');
          // Email auth screen disabled - using web OAuth only
          return false;
        },
      );
    } catch (e) {
      debugPrint('Error during authentication: $e');
      return false;
    }
  }

  /// Clears stored tokens (logout)
  static Future<void> clearTokens(StravaClient client) async {
    try {
      await client.auth.deauthorize();
      debugPrint('Tokens cleared successfully');
    } catch (e) {
      debugPrint('Error clearing tokens: $e');
    }
  }
}
