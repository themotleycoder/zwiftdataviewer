import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_strava_api/flutter_strava_api.dart';
import 'package:zwiftdataviewer/compatibility/streams_compat.dart';
import 'package:zwiftdataviewer/di/providers/strava_client_provider.dart';
import '../models/segment_streams.dart';

/// Provider for fetching segment elevation streams
/// This provides the exact elevation profile for each segment from Strava
final segmentStreamsProvider = FutureProvider.autoDispose
    .family<SegmentStreams, int>((ref, segmentId) async {
  if (segmentId <= 0) {
    return SegmentStreams();
  }

  try {
    final client = ref.watch(stravaClientProvider);

    final result = await client.streams.getSegmentStreams(
      segmentId.toString(),
      keys: [StreamType.distance, StreamType.altitude],
      keyByType: true,
    );

    return result.fold(
      (streamsMap) {
        // Convert Map<String, StreamData> to SegmentStreams model
        return SegmentStreams(
          distance: streamsMap['distance'] ?? streamsMap[StreamType.distance],
          altitude: streamsMap['altitude'] ?? streamsMap[StreamType.altitude],
        );
      },
      (error) {
        if (kDebugMode) {
          print(
              'Error fetching segment streams for $segmentId: ${error.message}');
        }
        return SegmentStreams();
      },
    );
  } catch (e) {
    if (kDebugMode) {
      print('Error fetching segment streams for $segmentId: $e');
    }
    return SegmentStreams();
  }
});
