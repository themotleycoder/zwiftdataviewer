import 'package:zwiftdataviewer/compatibility/streams_compat.dart';

abstract class StreamsRepository {
  Future<StreamsDetailCollection> loadStreams(int activityId);
}
