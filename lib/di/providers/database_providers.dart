import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zwiftdataviewer/utils/database/database_helper.dart';
import 'package:zwiftdataviewer/utils/database/services/activity_service.dart';
import 'package:zwiftdataviewer/utils/database/services/climb_analysis_service.dart';
import 'package:zwiftdataviewer/utils/database/services/segment_effort_service.dart';

/// Provider for the database helper singleton.
/// This manages the SQLite database connection.
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

/// Provider for the segment effort service.
/// Handles all segment effort database operations.
final segmentEffortServiceProvider = Provider<SegmentEffortService>((ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return SegmentEffortService(databaseHelper: dbHelper);
});

/// Provider for the climb analysis service.
/// Handles climb analysis caching and retrieval.
final climbAnalysisServiceProvider = Provider<ClimbAnalysisService>((ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  return ClimbAnalysisService(databaseHelper: dbHelper);
});

/// Provider for the activity service.
/// Handles all activity-related database operations.
/// Depends on SegmentEffortService for loading/saving segment efforts with activities.
final activityServiceProvider = Provider<ActivityService>((ref) {
  final dbHelper = ref.watch(databaseHelperProvider);
  final segmentEffortService = ref.watch(segmentEffortServiceProvider);
  return ActivityService(
    databaseHelper: dbHelper,
    segmentEffortService: segmentEffortService,
  );
});
