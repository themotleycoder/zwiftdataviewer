import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zwiftdataviewer/models/routedata.dart';
import 'package:zwiftdataviewer/utils/repository/filerepository.dart';

// Provider for route data
//
// This provider fetches route data from the file repository.
// It contains information about all available routes in Zwift.
final routeDataProvider =
    FutureProvider<Map<int, List<RouteData>>>((ref) async {
  try {
    // Load from file repository
    return await loadRouteDataFromFile();
  } catch (e) {
    // Log the error for debugging purposes
    if (kDebugMode) {
      debugPrint('Error loading route data from file: $e');
    }

    // Return empty data instead of rethrowing
    // This allows the UI to show an empty state rather than an error
    return {};
  }
});

// Loads route data from the file repository
//
// This function fetches route data from the file repository.
Future<Map<int, List<RouteData>>> loadRouteDataFromFile() async {
  try {
    FileRepository repository = FileRepository();
    return await repository.loadRouteData();
  } catch (e) {
    if (kDebugMode) {
      debugPrint('Error in loadRouteDataFromFile: $e');
    }
    rethrow; // Let the provider handle the error
  }
}
