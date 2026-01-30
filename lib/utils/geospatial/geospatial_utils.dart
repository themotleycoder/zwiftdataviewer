import 'dart:math' as math;
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

class GeospatialUtils {
  /// Earth's radius in meters
  static const double earthRadiusMeters = 6371000.0;

  /// Decodes a polyline string into a list of LatLng coordinates
  /// Uses Google's polyline algorithm
  /// Reference: https://developers.google.com/maps/documentation/utilities/polylinealgorithm
  static List<gmaps.LatLng> decodePolyline(String encoded) {
    List<gmaps.LatLng> points = [];
    int index = 0;
    int len = encoded.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b;
      int shift = 0;
      int result = 0;

      // Decode latitude
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;

      // Decode longitude
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      // Convert to decimal degrees
      double latDecimal = lat / 1e5;
      double lngDecimal = lng / 1e5;

      points.add(gmaps.LatLng(latDecimal, lngDecimal));
    }

    return points;
  }

  /// Encodes a list of LatLng coordinates into a polyline string
  /// Uses Google's polyline algorithm
  static String encodePolyline(List<gmaps.LatLng> points) {
    StringBuffer encoded = StringBuffer();
    int prevLat = 0;
    int prevLng = 0;

    for (final point in points) {
      int lat = (point.latitude * 1e5).round();
      int lng = (point.longitude * 1e5).round();

      int dLat = lat - prevLat;
      int dLng = lng - prevLng;

      encoded.write(_encodeValue(dLat));
      encoded.write(_encodeValue(dLng));

      prevLat = lat;
      prevLng = lng;
    }

    return encoded.toString();
  }

  /// Encodes a single value for polyline encoding
  static String _encodeValue(int value) {
    StringBuffer encoded = StringBuffer();
    value = (value < 0 ? ~(value << 1) : (value << 1));

    while (value >= 0x20) {
      encoded.writeCharCode((0x20 | (value & 0x1f)) + 63);
      value >>= 5;
    }

    encoded.writeCharCode(value + 63);
    return encoded.toString();
  }

  /// Calculates the Haversine distance between two points in meters
  static double distanceBetween(gmaps.LatLng point1, gmaps.LatLng point2) {
    final lat1Rad = _degreesToRadians(point1.latitude);
    final lat2Rad = _degreesToRadians(point2.latitude);
    final dLat = _degreesToRadians(point2.latitude - point1.latitude);
    final dLng = _degreesToRadians(point2.longitude - point1.longitude);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadiusMeters * c;
  }

  /// Calculates the cumulative distance along a path
  static List<double> calculateCumulativeDistances(List<gmaps.LatLng> points) {
    if (points.isEmpty) return [];

    List<double> distances = [0.0];
    double cumulative = 0.0;

    for (int i = 1; i < points.length; i++) {
      cumulative += distanceBetween(points[i - 1], points[i]);
      distances.add(cumulative);
    }

    return distances;
  }

  /// Calculates the shortest distance from a point to a line segment
  /// Returns distance in meters
  static double distanceToSegment(
    gmaps.LatLng point,
    gmaps.LatLng lineStart,
    gmaps.LatLng lineEnd,
  ) {
    // Convert to approximate meters for easier calculation
    // This is a simplification that works well for short distances
    final pX = point.latitude;
    final pY = point.longitude;
    final x1 = lineStart.latitude;
    final y1 = lineStart.longitude;
    final x2 = lineEnd.latitude;
    final y2 = lineEnd.longitude;

    final dx = x2 - x1;
    final dy = y2 - y1;

    if (dx == 0 && dy == 0) {
      // Line segment is a point
      return distanceBetween(point, lineStart);
    }

    // Calculate the t parameter which represents the point on the line segment
    // closest to our point
    final t = math.max(
      0,
      math.min(
        1,
        ((pX - x1) * dx + (pY - y1) * dy) / (dx * dx + dy * dy),
      ),
    );

    // Calculate the closest point on the line segment
    final closestX = x1 + t * dx;
    final closestY = y1 + t * dy;
    final closestPoint = gmaps.LatLng(closestX, closestY);

    return distanceBetween(point, closestPoint);
  }

  /// Calculates the minimum distance from a point to a polyline
  /// Returns distance in meters
  static double distanceToPolyline(
    gmaps.LatLng point,
    List<gmaps.LatLng> polyline,
  ) {
    if (polyline.isEmpty) return double.infinity;
    if (polyline.length == 1) return distanceBetween(point, polyline[0]);

    double minDistance = double.infinity;

    for (int i = 0; i < polyline.length - 1; i++) {
      final distance = distanceToSegment(point, polyline[i], polyline[i + 1]);
      if (distance < minDistance) {
        minDistance = distance;
      }
    }

    return minDistance;
  }

  /// Calculates the overlap percentage between two polylines
  /// Returns a value between 0 and 100
  ///
  /// Algorithm:
  /// 1. For each point in polyline1, find the minimum distance to polyline2
  /// 2. Count points that are within the threshold distance (default 50m)
  /// 3. Return percentage of points within threshold
  static double calculateOverlapPercentage(
    List<gmaps.LatLng> polyline1,
    List<gmaps.LatLng> polyline2, {
    double thresholdMeters = 50.0,
  }) {
    if (polyline1.isEmpty || polyline2.isEmpty) return 0.0;

    int pointsWithinThreshold = 0;

    for (final point in polyline1) {
      final distance = distanceToPolyline(point, polyline2);
      if (distance <= thresholdMeters) {
        pointsWithinThreshold++;
      }
    }

    return (pointsWithinThreshold / polyline1.length) * 100.0;
  }

  /// Calculates bidirectional overlap percentage
  /// Returns the average of polyline1->polyline2 and polyline2->polyline1 overlap
  static double calculateBidirectionalOverlap(
    List<gmaps.LatLng> polyline1,
    List<gmaps.LatLng> polyline2, {
    double thresholdMeters = 50.0,
  }) {
    final overlap1to2 = calculateOverlapPercentage(
      polyline1,
      polyline2,
      thresholdMeters: thresholdMeters,
    );

    final overlap2to1 = calculateOverlapPercentage(
      polyline2,
      polyline1,
      thresholdMeters: thresholdMeters,
    );

    return (overlap1to2 + overlap2to1) / 2.0;
  }

  /// Smooths a list of values using a moving average window
  /// Used for smoothing elevation and gradient data
  static List<double> smoothData(List<double> data, int windowSize) {
    if (data.isEmpty || windowSize <= 0) return data;
    if (windowSize == 1) return List.from(data);

    List<double> smoothed = [];
    int halfWindow = windowSize ~/ 2;

    for (int i = 0; i < data.length; i++) {
      int start = math.max(0, i - halfWindow);
      int end = math.min(data.length - 1, i + halfWindow);

      double sum = 0.0;
      int count = 0;

      for (int j = start; j <= end; j++) {
        sum += data[j];
        count++;
      }

      smoothed.add(sum / count);
    }

    return smoothed;
  }

  /// Calculates gradient (%) between two points given their elevations and distance
  static double calculateGradient(
    double elevationStart,
    double elevationEnd,
    double distanceMeters,
  ) {
    if (distanceMeters == 0) return 0.0;
    return ((elevationEnd - elevationStart) / distanceMeters) * 100.0;
  }

  /// Converts degrees to radians
  static double _degreesToRadians(double degrees) {
    return degrees * math.pi / 180.0;
  }

  /// Converts radians to degrees
  static double _radiansToDegrees(double radians) {
    return radians * 180.0 / math.pi;
  }

  /// Calculates the bearing between two points in degrees
  /// North = 0°, East = 90°, South = 180°, West = 270°
  static double bearingBetween(gmaps.LatLng point1, gmaps.LatLng point2) {
    final lat1Rad = _degreesToRadians(point1.latitude);
    final lat2Rad = _degreesToRadians(point2.latitude);
    final dLng = _degreesToRadians(point2.longitude - point1.longitude);

    final y = math.sin(dLng) * math.cos(lat2Rad);
    final x = math.cos(lat1Rad) * math.sin(lat2Rad) -
        math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(dLng);

    final bearing = math.atan2(y, x);
    return (_radiansToDegrees(bearing) + 360) % 360;
  }

  /// Expands bounds by a given margin (in degrees)
  /// Useful for creating bounding boxes for segment searches
  static Map<String, double> expandBounds(
    Map<String, double> bounds, {
    double marginDegrees = 0.01,
  }) {
    return {
      'minLat': bounds['minLat']! - marginDegrees,
      'maxLat': bounds['maxLat']! + marginDegrees,
      'minLng': bounds['minLng']! - marginDegrees,
      'maxLng': bounds['maxLng']! + marginDegrees,
    };
  }

  /// Checks if a point is within bounds
  static bool isPointInBounds(
    gmaps.LatLng point,
    Map<String, double> bounds,
  ) {
    return point.latitude >= bounds['minLat']! &&
        point.latitude <= bounds['maxLat']! &&
        point.longitude >= bounds['minLng']! &&
        point.longitude <= bounds['maxLng']!;
  }
}
