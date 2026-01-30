import 'package:flutter_strava_api/flutter_strava_api.dart';

/// Compatibility layer for Streams API migration from v0.x to v1.0.0
///
/// The new API returns Result<Map<String, StreamData>> instead of StreamsDetailCollection.
/// This wrapper provides backward compatibility for existing code.

/// Wrapper for StreamsDetailCollection to maintain backward compatibility
class StreamsDetailCollection {
  final Map<String, StreamData>? _streams;

  StreamsDetailCollection([this._streams]);

  /// Create from v1.0.0 Result<Map<String, StreamData>>
  factory StreamsDetailCollection.fromResult(
      Result<Map<String, StreamData>> result) {
    return result.fold(
      (streams) => StreamsDetailCollection(streams),
      (error) => StreamsDetailCollection(null),
    );
  }

  Map<String, StreamData>? get streams => _streams;

  // Getters for individual stream types
  StreamData? get time => _streams?['time'];
  StreamData? get distance => _streams?['distance'];
  StreamData? get latlng => _streams?['latlng'];
  StreamData? get altitude => _streams?['altitude'];
  StreamData? get velocitySmooth => _streams?['velocity_smooth'];
  StreamData? get heartrate => _streams?['heartrate'];
  StreamData? get cadence => _streams?['cadence'];
  StreamData? get watts => _streams?['watts'];
  StreamData? get temp => _streams?['temp'];
  StreamData? get moving => _streams?['moving'];
  StreamData? get gradeSmooth => _streams?['grade_smooth'];
}

/// Stream type constants for backward compatibility
class StreamType {
  static const String time = 'time';
  static const String distance = 'distance';
  static const String latlng = 'latlng';
  static const String altitude = 'altitude';
  static const String velocitySmooth = 'velocity_smooth';
  static const String heartrate = 'heartrate';
  static const String cadence = 'cadence';
  static const String watts = 'watts';
  static const String temp = 'temp';
  static const String moving = 'moving';
  static const String gradeSmooth = 'grade_smooth';
}
