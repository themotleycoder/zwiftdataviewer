import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

import 'package:zwiftdataviewer/models/climb_analysis.dart';

/// Official Zwift KOM/QOM climbs data
/// Source: https://zwiftinsider.com/koms/
class ZwiftKoms {
  /// Gets all official Zwift climbs
  static List<ZwiftClimb> getAllClimbs() {
    return [
      // WATOPIA
      ZwiftClimb(
        name: 'Alpe du Zwift',
        world: 'Watopia',
        distance: 12070,
        elevationGain: 1034,
        avgGradient: 8.5,
        maxGradient: 11.5,
        category: 0, // HC
      ),
      ZwiftClimb(
        name: 'Epic KOM',
        world: 'Watopia',
        distance: 8890,
        elevationGain: 319,
        avgGradient: 3.6,
        maxGradient: 15.0,
        category: 2,
      ),
      ZwiftClimb(
        name: 'Epic KOM Reverse',
        world: 'Watopia',
        distance: 8860,
        elevationGain: 315,
        avgGradient: 3.6,
        maxGradient: 15.0,
        category: 2,
      ),
      ZwiftClimb(
        name: 'Volcano KOM',
        world: 'Watopia',
        distance: 3160,
        elevationGain: 191,
        avgGradient: 6.0,
        maxGradient: 16.0,
        category: 3,
      ),
      ZwiftClimb(
        name: 'Volcano KOM Reverse',
        world: 'Watopia',
        distance: 3160,
        elevationGain: 191,
        avgGradient: 6.0,
        maxGradient: 16.0,
        category: 3,
      ),
      ZwiftClimb(
        name: 'Titans Grove KOM',
        world: 'Watopia',
        distance: 1850,
        elevationGain: 94,
        avgGradient: 5.1,
        maxGradient: 14.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'Titans Grove KOM Reverse',
        world: 'Watopia',
        distance: 1850,
        elevationGain: 94,
        avgGradient: 5.1,
        maxGradient: 14.0,
        category: 4,
      ),

      // MAKURI ISLANDS
      ZwiftClimb(
        name: 'Masanori Sprint',
        world: 'Makuri Islands',
        distance: 640,
        elevationGain: 26,
        avgGradient: 4.0,
        maxGradient: 9.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'Castle KOM',
        world: 'Makuri Islands',
        distance: 2120,
        elevationGain: 121,
        avgGradient: 5.7,
        maxGradient: 15.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'Castle Reverse KOM',
        world: 'Makuri Islands',
        distance: 2130,
        elevationGain: 118,
        avgGradient: 5.5,
        maxGradient: 15.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'Neon Flats KOM',
        world: 'Makuri Islands',
        distance: 870,
        elevationGain: 48,
        avgGradient: 5.5,
        maxGradient: 11.0,
        category: 4,
      ),

      // FRANCE
      ZwiftClimb(
        name: 'Ven-Top',
        world: 'France',
        distance: 21790,
        elevationGain: 1585,
        avgGradient: 7.3,
        maxGradient: 11.0,
        category: 0, // HC
      ),
      ZwiftClimb(
        name: 'Petit KOM',
        world: 'France',
        distance: 1070,
        elevationGain: 84,
        avgGradient: 7.8,
        maxGradient: 13.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'Ballon Sprint',
        world: 'France',
        distance: 1540,
        elevationGain: 98,
        avgGradient: 6.4,
        maxGradient: 11.0,
        category: 4,
      ),

      // LONDON
      ZwiftClimb(
        name: 'Box Hill KOM',
        world: 'London',
        distance: 1700,
        elevationGain: 76,
        avgGradient: 4.5,
        maxGradient: 10.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'Fox Hill',
        world: 'London',
        distance: 640,
        elevationGain: 28,
        avgGradient: 4.4,
        maxGradient: 8.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'Leith Hill',
        world: 'London',
        distance: 1700,
        elevationGain: 98,
        avgGradient: 5.8,
        maxGradient: 14.0,
        category: 4,
      ),

      // NEW YORK
      ZwiftClimb(
        name: 'KOM (After Party)',
        world: 'New York',
        distance: 1680,
        elevationGain: 70,
        avgGradient: 4.2,
        maxGradient: 8.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'KOM Reverse (After Party)',
        world: 'New York',
        distance: 1680,
        elevationGain: 66,
        avgGradient: 3.9,
        maxGradient: 8.0,
        category: 4,
      ),

      // INNSBRUCK
      ZwiftClimb(
        name: 'Innsbruck KOM',
        world: 'Innsbruck',
        distance: 7390,
        elevationGain: 564,
        avgGradient: 7.6,
        maxGradient: 12.0,
        category: 1,
      ),
      ZwiftClimb(
        name: 'Innsbruck KOM Reverse',
        world: 'Innsbruck',
        distance: 7420,
        elevationGain: 564,
        avgGradient: 7.6,
        maxGradient: 12.0,
        category: 1,
      ),

      // RICHMOND
      ZwiftClimb(
        name: '23rd Street',
        world: 'Richmond',
        distance: 2040,
        elevationGain: 82,
        avgGradient: 4.0,
        maxGradient: 9.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'Libby Hill',
        world: 'Richmond',
        distance: 610,
        elevationGain: 34,
        avgGradient: 5.5,
        maxGradient: 15.0,
        category: 4,
      ),

      // YORKSHIRE
      ZwiftClimb(
        name: 'Yorkshire KOM',
        world: 'Yorkshire',
        distance: 2150,
        elevationGain: 127,
        avgGradient: 5.9,
        maxGradient: 12.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'Yorkshire KOM Reverse',
        world: 'Yorkshire',
        distance: 2150,
        elevationGain: 126,
        avgGradient: 5.9,
        maxGradient: 12.0,
        category: 4,
      ),

      // SCOTLAND
      ZwiftClimb(
        name: 'Sgurr Summit',
        world: 'Scotland',
        distance: 2860,
        elevationGain: 156,
        avgGradient: 5.5,
        maxGradient: 14.0,
        category: 3,
      ),
      ZwiftClimb(
        name: 'Sgurr Summit Reverse',
        world: 'Scotland',
        distance: 2860,
        elevationGain: 153,
        avgGradient: 5.3,
        maxGradient: 14.0,
        category: 3,
      ),

      // PARIS
      ZwiftClimb(
        name: 'Pavé KOM',
        world: 'Paris',
        distance: 1450,
        elevationGain: 96,
        avgGradient: 6.6,
        maxGradient: 11.0,
        category: 4,
      ),
      ZwiftClimb(
        name: 'Pavé KOM Reverse',
        world: 'Paris',
        distance: 1450,
        elevationGain: 95,
        avgGradient: 6.6,
        maxGradient: 11.0,
        category: 4,
      ),
    ];
  }

  /// Gets climbs for a specific world
  static List<ZwiftClimb> getClimbsForWorld(String world) {
    return getAllClimbs()
        .where((climb) => climb.world.toLowerCase() == world.toLowerCase())
        .toList();
  }

  /// Attempts to find climbs for an activity based on its name
  static List<ZwiftClimb> getClimbsForActivity(String activityName) {
    // Parse world name from activity
    final worldPrefixes = {
      'Watopia': 'Watopia',
      'France': 'France',
      'Makuri Islands': 'Makuri Islands',
      'London': 'London',
      'New York': 'New York',
      'Innsbruck': 'Innsbruck',
      'Richmond': 'Richmond',
      'Yorkshire': 'Yorkshire',
      'Scotland': 'Scotland',
      'Paris': 'Paris',
    };

    for (final entry in worldPrefixes.entries) {
      if (activityName.contains(entry.key)) {
        return getClimbsForWorld(entry.value);
      }
    }

    return [];
  }
}

/// Represents a Zwift KOM/climb
class ZwiftClimb {
  final String name;
  final String world;
  final double distance; // meters
  final double elevationGain; // meters
  final double avgGradient; // percentage
  final double maxGradient; // percentage
  final int? category; // 0=HC, 1=Cat1, 2=Cat2, 3=Cat3, 4=Cat4

  ZwiftClimb({
    required this.name,
    required this.world,
    required this.distance,
    required this.elevationGain,
    required this.avgGradient,
    required this.maxGradient,
    this.category,
  });

  /// Convert to ClimbWithSegments for display
  ClimbWithSegments toClimbWithSegments() {
    // Create DetectedClimb
    final detectedClimb = DetectedClimb(
      startIndex: 0,
      endIndex: 0,
      distance: distance,
      elevationGain: elevationGain,
      avgGradient: avgGradient,
      maxGradient: maxGradient,
      points: <gmaps.LatLng>[], // No GPS data for Zwift climbs
      bounds: GeoBounds(minLat: 0, maxLat: 0, minLng: 0, maxLng: 0),
    );

    // Create MatchedSegment
    final matchedSegment = MatchedSegment(
      segmentId: name.hashCode,
      name: name,
      overlapPercentage: 100.0,
      climbCategory: category,
      distance: distance,
      avgGrade: avgGradient,
      elevationGain: elevationGain,
      maxGrade: maxGradient,
    );

    return ClimbWithSegments(
      climb: detectedClimb,
      segments: [matchedSegment],
    );
  }
}
