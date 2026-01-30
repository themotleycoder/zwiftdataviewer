import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_strava_api/flutter_strava_api.dart';
import 'package:http/http.dart' as http;
import 'package:zwiftdataviewer/compatibility/streams_compat.dart';
import 'package:zwiftdataviewer/utils/database/services/activity_service.dart';
import 'package:zwiftdataviewer/utils/repository/activitesrepository.dart';
import 'package:zwiftdataviewer/utils/repository/streamsrepository.dart';
import 'package:zwiftdataviewer/utils/storage/tiered_storage_manager.dart';

/// SQLite-only repository for activities
///
/// This repository provides a simplified data access layer using only SQLite as the data store.
/// It implements connectivity monitoring to track online/offline status for potential Strava API usage.
/// All data is stored and retrieved from the local SQLite database.
///
/// Supports dependency injection for better testability. If no services are provided,
/// creates default instances (for backwards compatibility with singleton pattern).
class HybridActivitiesRepository
    implements ActivitiesRepository, StreamsRepository {
  final ActivityService _sqliteService;
  final TieredStorageManager _storageManager;

  bool _isOnline = false;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  // Singleton pattern (for backwards compatibility)
  static HybridActivitiesRepository? _instance;

  /// Creates a HybridActivitiesRepository with dependency injection.
  /// If no services are provided, uses default instances.
  factory HybridActivitiesRepository({
    ActivityService? activityService,
    TieredStorageManager? storageManager,
  }) {
    // For backwards compatibility, return singleton if no dependencies provided
    if (activityService == null && storageManager == null) {
      _instance ??= HybridActivitiesRepository._internal(
        activityService: ActivityService(),
        storageManager: TieredStorageManager(),
      );
      return _instance!;
    }

    // Create new instance with provided dependencies
    return HybridActivitiesRepository._internal(
      activityService: activityService ?? ActivityService(),
      storageManager: storageManager ?? TieredStorageManager(),
    );
  }

  HybridActivitiesRepository._internal({
    required ActivityService activityService,
    required TieredStorageManager storageManager,
  })  : _sqliteService = activityService,
        _storageManager = storageManager {
    // Initialize connectivity status
    _checkConnectivity();

    // Listen for connectivity changes
    _connectivitySubscription =
        Connectivity().onConnectivityChanged.listen((result) {
      if (result.isNotEmpty) {
        _handleConnectivityChange(result.first);
      }
    });
  }

  /// Disposes of resources (call when no longer needed).
  void dispose() {
    _connectivitySubscription?.cancel();
  }

  /// Checks the current connectivity status
  Future<void> _checkConnectivity() async {
    try {
      final result = await Connectivity().checkConnectivity();
      final initialOnlineStatus = !result.contains(ConnectivityResult.none);

      if (kDebugMode) {
        print(
            'Connectivity check - Device status: $initialOnlineStatus (${result.toString()})');
      }

      // If we think we're online based on device connectivity, verify with actual internet check
      if (initialOnlineStatus) {
        try {
          // Try to reach Strava API (more reliable than google.com and proves we can reach Strava)
          final response = await http
              .head(
                Uri.parse('https://www.strava.com/api/v3/athlete'),
              )
              .timeout(const Duration(seconds: 3));

          _isOnline = response.statusCode >= 200 && response.statusCode < 500;
          if (kDebugMode) {
            print(
                'Internet connectivity check: ${_isOnline ? 'Online' : 'Offline'} (status: ${response.statusCode})');
          }
        } catch (e) {
          if (kDebugMode) {
            print(
                'Internet connectivity check failed: $e - assuming online based on device connectivity');
          }
          // If the check fails but device says we have connectivity, assume online
          // (the check might fail due to various reasons but we likely have internet)
          _isOnline = true;
        }
      } else {
        _isOnline = false;
        if (kDebugMode) {
          print('Device reports no connectivity');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error checking connectivity: $e');
      }
      _isOnline = false;
    }
  }

  /// Handles connectivity changes
  ///
  /// This method is called when the device's connectivity changes.
  /// It updates the online status for potential Strava API usage.
  Future<void> _handleConnectivityChange(ConnectivityResult result) async {
    final initialOnlineStatus = result != ConnectivityResult.none;

    // Do a thorough connectivity check
    if (initialOnlineStatus) {
      await _checkConnectivity();
    } else {
      _isOnline = false;
    }

    if (kDebugMode) {
      print('Connectivity changed: ${_isOnline ? 'Online' : 'Offline'}');
    }
  }

  /// Gets whether the device is online
  bool get isOnline => _isOnline;

  // ActivitiesRepository implementation

  @override
  Future<List<SummaryActivity?>?> loadActivities(
      int beforeDate, int afterDate) async {
    try {
      final activities =
          await _sqliteService.loadActivities(beforeDate, afterDate);

      if (kDebugMode) {
        print('Retrieved ${activities?.length ?? 0} activities from SQLite');
      }

      return activities;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading activities: $e');
      }
      rethrow;
    }
  }

  @override
  Future<DetailedActivity?> loadActivityDetail(int activityId) async {
    try {
      // Record access to optimize storage for this activity
      await _storageManager.recordActivityAccess(activityId);

      final activityDetail = await _sqliteService.getActivityDetail(activityId);

      if (activityDetail != null) {
        // Optimize storage for this activity
        await _storageManager.optimizeStorageForActivity(activityId);
      }

      if (kDebugMode) {
        print('Retrieved activity detail for ID $activityId from SQLite');
      }

      return activityDetail;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading activity detail: $e');
      }
      rethrow;
    }
  }

  @override
  Future<List<PhotoActivity>> loadActivityPhotos(int activityId) async {
    try {
      // Record access to optimize storage for this activity
      await _storageManager.recordActivityAccess(activityId);

      final photos = await _sqliteService.loadActivityPhotos(activityId);

      if (photos.isNotEmpty) {
        // Optimize storage for this activity
        await _storageManager.optimizeStorageForActivity(activityId);
      }

      if (kDebugMode) {
        print(
            'Retrieved ${photos.length} photos for activity ID $activityId from SQLite');
      }

      return photos;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading activity photos: $e');
      }
      return []; // Return empty list on error
    }
  }

  @override
  Future saveActivities(List<SummaryActivity> activities) async {
    try {
      await _sqliteService.saveActivities(activities);

      if (kDebugMode) {
        print('Saved ${activities.length} activities to SQLite');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving activities: $e');
      }
      rethrow;
    }
  }

  // StreamsRepository implementation

  @override
  Future<StreamsDetailCollection> loadStreams(int activityId) async {
    try {
      // Record access to optimize storage for this activity
      await _storageManager.recordActivityAccess(activityId);

      final streams = await _sqliteService.loadStreams(activityId);

      if (streams.streams?.isNotEmpty == true) {
        // Optimize storage for this activity
        await _storageManager.optimizeStorageForActivity(activityId);
      }

      if (kDebugMode) {
        print('Retrieved streams for activity ID $activityId from SQLite');
      }

      return streams;
    } catch (e) {
      if (kDebugMode) {
        print('Error loading streams: $e');
      }
      return StreamsDetailCollection(); // Return empty collection on error
    }
  }

  // Additional methods

  /// Saves activity details
  Future<void> saveActivityDetail(DetailedActivity activity) async {
    try {
      await _sqliteService.saveActivityDetail(activity);

      if (kDebugMode) {
        print('Saved activity detail for ID ${activity.id} to SQLite');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving activity detail: $e');
      }
      rethrow;
    }
  }

  /// Saves activity photos
  Future<void> saveActivityPhotos(
      int activityId, List<PhotoActivity> photos) async {
    try {
      await _sqliteService.saveActivityPhotos(activityId, photos);

      if (kDebugMode) {
        print(
            'Saved ${photos.length} photos for activity ID $activityId to SQLite');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving activity photos: $e');
      }
      rethrow;
    }
  }

  /// Saves activity streams
  Future<void> saveStreams(
      int activityId, StreamsDetailCollection streams) async {
    try {
      await _sqliteService.saveStreams(activityId, streams);

      if (kDebugMode) {
        print('Saved streams for activity ID $activityId to SQLite');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving streams: $e');
      }
      rethrow;
    }
  }

  /// Deletes activities
  Future<int> deleteActivities(List<int> activityIds) async {
    try {
      final deletedCount = await _sqliteService.deleteActivities(activityIds);

      if (kDebugMode) {
        print('Deleted $deletedCount activities from SQLite');
      }

      return deletedCount;
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting activities: $e');
      }
      return 0;
    }
  }
}
