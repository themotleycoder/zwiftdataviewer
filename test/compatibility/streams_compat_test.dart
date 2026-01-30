import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_strava_api/flutter_strava_api.dart';
import 'package:zwiftdataviewer/compatibility/streams_compat.dart';

void main() {
  group('StreamsDetailCollection', () {
    test('should create from successful Result', () {
      // Create mock stream data
      final mockStreams = {
        'distance': StreamData(
          seriesType: 'distance',
          resolution: 'high',
          data: [0, 100, 200, 300],
        ),
        'altitude': StreamData(
          seriesType: 'altitude',
          resolution: 'high',
          data: [0, 10, 20, 15],
        ),
      };

      final result = Result<Map<String, StreamData>>.success(mockStreams);
      final collection = StreamsDetailCollection.fromResult(result);

      expect(collection.streams, isNotNull);
      expect(collection.streams!.length, equals(2));
      expect(collection.distance, isNotNull);
      expect(collection.altitude, isNotNull);
      expect(collection.distance!.data.length, equals(4));
    });

    test('should create empty collection from error Result', () {
      final result = Result<Map<String, StreamData>>.failure(
        HttpError('Test error', 404),
      );
      final collection = StreamsDetailCollection.fromResult(result);

      expect(collection.streams, isNull);
    });

    test('should access individual streams by type', () {
      final mockStreams = {
        StreamType.time: StreamData(
          seriesType: 'time',
          resolution: 'high',
          data: [0, 1, 2, 3],
        ),
        StreamType.heartrate: StreamData(
          seriesType: 'heartrate',
          resolution: 'high',
          data: [120, 130, 140, 135],
        ),
      };

      final collection = StreamsDetailCollection(mockStreams);

      expect(collection.time, isNotNull);
      expect(collection.heartrate, isNotNull);
      expect(collection.time!.data.length, equals(4));
      expect(collection.heartrate!.data[2], equals(140));
    });
  });

  group('StreamType', () {
    test('should have correct constant values', () {
      expect(StreamType.time, equals('time'));
      expect(StreamType.distance, equals('distance'));
      expect(StreamType.altitude, equals('altitude'));
      expect(StreamType.velocitySmooth, equals('velocity_smooth'));
      expect(StreamType.heartrate, equals('heartrate'));
      expect(StreamType.cadence, equals('cadence'));
      expect(StreamType.watts, equals('watts'));
      expect(StreamType.gradeSmooth, equals('grade_smooth'));
    });
  });
}
