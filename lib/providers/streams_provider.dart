import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_strava_api/flutter_strava_api.dart';
import 'package:zwiftdataviewer/compatibility/streams_compat.dart';
import 'package:zwiftdataviewer/di/providers/database_providers.dart';
import 'package:zwiftdataviewer/di/providers/strava_client_provider.dart';

import '../utils/repository/filerepository.dart';
import '../utils/repository/webrepository.dart';

// Provider for activity streams data
//
// This provider fetches stream data (time series data) for a specific activity.
// It uses either the file repository (in debug mode) or the web repository.
// The provider is auto-disposed when no longer needed and takes an activity ID parameter.
final streamsProvider = FutureProvider.autoDispose
    .family<StreamsDetailCollection, int>((ref, id) async {
  if (id <= 0) {
    return StreamsDetailCollection(); // Return empty collection for invalid ID
  }

  try {
    final FileRepository fileRepository = FileRepository();
    final activityService = ref.watch(activityServiceProvider);
    final client = ref.watch(stravaClientProvider);
    final WebRepository webRepository = WebRepository(
        client: client,
        activityService: activityService);

    if (kDebugMode) {
      return await fileRepository.loadStreams(id);
    } else {
      return await webRepository.loadStreams(id);
    }
  } catch (e) {
    if (kDebugMode) {
      print('Error in streamsProvider: $e');
    }
    // Return an empty StreamsDetailCollection in case of error
    return StreamsDetailCollection();
  }
});
