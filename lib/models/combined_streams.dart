/// Data class representing a single point of combined stream data
///
/// This holds values from multiple streams at a single point in time/distance,
/// making it easier to work with synchronized data from different streams.
class CombinedStreams {
  final double distance;
  final double time;
  final double altitude;
  final double heartrate;
  final double cadence;
  final double watts;
  final double grade;

  CombinedStreams(
    this.distance,
    this.time,
    this.altitude,
    this.heartrate,
    this.cadence,
    this.watts,
    this.grade,
  );

  /// Alias for grade (for backward compatibility)
  double get gradeSmooth => grade;

  @override
  String toString() {
    return 'CombinedStreams(distance: $distance, time: $time, altitude: $altitude, '
        'hr: $heartrate, cadence: $cadence, watts: $watts, grade: $grade)';
  }
}
