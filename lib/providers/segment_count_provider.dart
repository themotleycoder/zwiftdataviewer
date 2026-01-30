import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zwiftdataviewer/di/providers/database_providers.dart';

// Provider for the count of unique segments
final segmentCountProvider = FutureProvider<int>((ref) async {
  try {
    final segmentEffortService = ref.watch(segmentEffortServiceProvider);
    final segments = await segmentEffortService.getUniqueSegments();
    return segments.length;
  } catch (e) {
    if (kDebugMode) {
      print('Error loading segment count: $e');
    }
    return 0;
  }
});
