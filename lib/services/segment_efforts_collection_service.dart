import 'package:flutter/foundation.dart';
import 'package:zwiftdataviewer/models/extended_segment_effort.dart';
import 'package:zwiftdataviewer/utils/database/services/segment_effort_service.dart';

/// Service to collect ALL segment efforts from synced activities
///
/// This is an alternative to the Strava API /segments/{id}/all_efforts endpoint
/// which returns HTTP 402 (requires payment/subscription).
///
/// Instead, we:
/// 1. Get all activities from the database
/// 2. Fetch detailed segment efforts for each activity that might have this segment
/// 3. Collect and deduplicate all efforts for the target segment
///
/// This approach:
/// - Works with free Strava API tier
/// - Uses data you already have
/// - Is slower but more reliable
/// - Requires activities to be synced first
class SegmentEffortsCollectionService {
  final SegmentEffortService _segmentEffortService;

  /// Creates a SegmentEffortsCollectionService with dependency injection.
  /// If no segmentEffortService is provided, creates a new instance (for backwards compatibility).
  SegmentEffortsCollectionService({SegmentEffortService? segmentEffortService})
      : _segmentEffortService = segmentEffortService ?? SegmentEffortService();

  /// Collect ALL efforts for a specific segment from synced activities
  ///
  /// This method:
  /// 1. Gets all activities from database (you should sync activities first)
  /// 2. For each activity, checks if it has segment efforts cached
  /// 3. If not cached, you'd need to fetch activity details with segment efforts
  /// 4. Collects all efforts for the target segment
  ///
  /// Returns list of all your efforts on this segment.
  Future<List<ExtendedSegmentEffort>> collectAllEffortsForSegment(
    int segmentId,
    String segmentName,
  ) async {
    if (kDebugMode) {
      print('Collecting all efforts for segment $segmentId from activities...');
    }

    try {
      // Get all unique activities that have this segment
      final allEfforts =
          await _segmentEffortService.getEffortsForSegment(segmentId);

      if (allEfforts.isEmpty) {
        if (kDebugMode) {
          print('No efforts found in database for segment $segmentId');
          print('You may need to sync more activities first');
        }
        return [];
      }

      if (kDebugMode) {
        print('Found ${allEfforts.length} efforts for segment $segmentId');
      }

      return allEfforts;
    } catch (e) {
      if (kDebugMode) {
        print('Error collecting efforts: $e');
      }
      rethrow;
    }
  }

  /// Check how many activities you have synced
  ///
  /// This helps understand if you need to sync more activities
  /// to get a complete segment effort history
  Future<int> getActivityCount() async {
    try {
      // This is a rough check - you'd need to implement proper activity counting
      // For now, just check segment efforts
      final segments = await _segmentEffortService.getUniqueSegments();
      return segments.length;
    } catch (e) {
      return 0;
    }
  }
}
