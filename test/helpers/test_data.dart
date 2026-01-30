import 'dart:convert';

// Factory methods producing Map<String, dynamic> matching DB column schemas.

Map<String, dynamic> makeSegmentEffortMap({
  int id = 1,
  int activityId = 100,
  int segmentId = 200,
  String segmentName = 'Alpe du Zwift',
  int elapsedTime = 3600,
  int movingTime = 3500,
  String startDate = '2025-01-15T10:00:00Z',
  String startDateLocal = '2025-01-15T11:00:00Z',
  double distance = 12000.0,
  int? startIndex,
  int? endIndex,
  double? averageWatts = 250.0,
  double? averageCadence = 85.0,
  double? averageHeartrate = 155.0,
  double? maxHeartrate = 175.0,
  int? prRank,
  int? hidden,
  double? elevationDifference = 1000.0,
  double? averageGrade = 8.5,
  int? climbCategory = 1,
}) {
  final jsonData = jsonEncode({
    'id': id,
    'elapsed_time': elapsedTime,
    'moving_time': movingTime,
    'start_date': startDate,
    'start_date_local': startDateLocal,
    'distance': distance,
    'start_index': startIndex,
    'end_index': endIndex,
    'average_watts': averageWatts,
    'average_cadence': averageCadence,
    'average_heartrate': averageHeartrate,
    'max_heartrate': maxHeartrate,
    'pr_rank': prRank,
    'hidden': hidden == 1,
    'segment': {
      'id': segmentId,
      'name': segmentName,
      'average_grade': averageGrade,
      'climb_category': climbCategory,
    },
  });

  return {
    'id': id,
    'activity_id': activityId,
    'segment_id': segmentId,
    'segment_name': segmentName,
    'elapsed_time': elapsedTime,
    'moving_time': movingTime,
    'start_date': startDate,
    'start_date_local': startDateLocal,
    'distance': distance,
    'start_index': startIndex,
    'end_index': endIndex,
    'average_watts': averageWatts,
    'average_cadence': averageCadence,
    'average_heartrate': averageHeartrate,
    'max_heartrate': maxHeartrate,
    'pr_rank': prRank,
    'hidden': hidden,
    'elevation_difference': elevationDifference,
    'average_grade': averageGrade,
    'climb_category': climbCategory,
    'json_data': jsonData,
  };
}

Map<String, dynamic> makeClimbAnalysisMap({
  int id = 1,
  int activityId = 100,
  int totalClimbs = 3,
  double totalElevationGain = 1500.0,
  String analyzedAt = '2025-01-15T12:00:00.000Z',
}) {
  final jsonData = jsonEncode({
    'activity_id': activityId,
    'total_climbs': totalClimbs,
    'total_elevation_gain': totalElevationGain,
    'climbs': [],
    'analyzed_at': analyzedAt,
  });

  return {
    'id': id,
    'activity_id': activityId,
    'total_climbs': totalClimbs,
    'total_elevation_gain': totalElevationGain,
    'analyzed_at': analyzedAt,
    'json_data': jsonData,
  };
}

Map<String, dynamic> makeActivityDetailMap({
  int id = 100,
}) {
  final jsonData = jsonEncode({
    'id': id,
    'name': 'Morning Ride',
    'distance': 50000.0,
    'moving_time': 7200,
    'elapsed_time': 7500,
    'total_elevation_gain': 800.0,
    'type': 'VirtualRide',
    'sport_type': 'VirtualRide',
    'start_date': '2025-01-15T08:00:00Z',
    'start_date_local': '2025-01-15T09:00:00Z',
    'timezone': '(GMT+01:00) Europe/London',
    'utc_offset': 3600.0,
    'athlete': {
      'id': 42,
      'resource_state': 1,
    },
    'segment_efforts': [],
  });

  return {
    'id': id,
    'json_data': jsonData,
  };
}

Map<String, dynamic> makeActivityPhotoMap({
  int id = 1,
  int activityId = 100,
  String photoId = '500',
  String? uniqueId = 'abc-123',
}) {
  final jsonData = jsonEncode({
    'id': photoId,
    'unique_id': uniqueId,
    'urls': {'100': 'https://example.com/photo.jpg'},
    'caption': 'Nice view',
  });

  return {
    'id': id,
    'activity_id': activityId,
    'photo_id': photoId,
    'unique_id': uniqueId,
    'json_data': jsonData,
  };
}
