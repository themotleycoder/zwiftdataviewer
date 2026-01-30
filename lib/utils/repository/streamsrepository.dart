import 'package:flutter_strava_api/flutter_strava_api.dart';
import 'package:zwiftdataviewer/compatibility/streams_compat.dart';

abstract class StreamsRepository {
  Future<StreamsDetailCollection> loadStreams(int activityId);
}
