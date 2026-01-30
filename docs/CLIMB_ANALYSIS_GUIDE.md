# Climb Detection & Segment Matching Implementation Guide

## Overview

This feature analyzes Strava activities to:
1. **Detect climbs** from elevation data using intelligent algorithms
2. **Match detected climbs** with Strava's categorized segments
3. **Store results** in both SQLite (offline) and Supabase (cloud) for fast access

## Architecture

### Tech Stack
- **Flutter/Dart** - Core implementation
- **Riverpod 2.3.6** - State management
- **SQLite** - Local caching
- **Supabase** - Cloud storage with RLS
- **Strava API** - Activity streams and segment exploration

### Data Flow
```
Strava API (streams) → Climb Detection → Segment Matching → Cache (SQLite + Supabase) → UI
```

### Key Components

| Component | Location | Purpose |
|-----------|----------|---------|
| **Models** | `/lib/models/climb_analysis.dart` | Data structures for climbs and segments |
| **Service** | `/lib/services/activity_climb_analysis_service.dart` | Core analysis logic |
| **Provider** | `/lib/providers/climb_analysis_provider.dart` | State management |
| **Database** | `/lib/utils/database/services/climb_analysis_service.dart` | SQLite persistence |
| **Cloud** | `/lib/utils/supabase/supabase_database_service.dart` | Supabase sync |
| **Utilities** | `/lib/utils/geospatial/geospatial_utils.dart` | Geospatial calculations |

## Algorithm Details

### Climb Detection

The algorithm detects climbs using the following criteria:

| Parameter | Value | Description |
|-----------|-------|-------------|
| **Minimum Gradient** | 3% | Sustained gradient to qualify as climbing |
| **Minimum Distance** | 500m | Shortest valid climb length |
| **Minimum Elevation Gain** | 50m | Minimum height gained |
| **Smoothing Window** | 100m | Distance window for gradient smoothing |
| **Merge Threshold** | 200m | Max descent between climbs to merge them |

#### Steps:
1. **Fetch Streams** - Get `latlng`, `altitude`, `distance`, `grade_smooth` from Strava
2. **Smooth Grades** - Apply moving average over 100m windows to remove GPS noise
3. **Identify Sections** - Find continuous sections where gradient ≥ 3%
4. **Validate Climbs** - Filter by minimum distance and elevation gain
5. **Merge Climbs** - Combine climbs separated by < 200m of descent

### Segment Matching

Matches detected climbs with Strava's segment database:

| Parameter | Value | Description |
|-----------|-------|-------------|
| **Overlap Threshold** | 60% | Minimum polyline overlap for match |
| **Proximity Distance** | 50m | Max distance for point-to-polyline matching |

#### Steps:
1. **Create Bounding Box** - Expand climb bounds by 0.005° (~550m at equator)
2. **Query Strava API** - Call `/segments/explore` with `min_cat=0&max_cat=4` (categorized climbs only)
3. **Decode Polylines** - Convert Google polyline format to lat/lng arrays
4. **Calculate Overlap** - Bidirectional point-to-polyline distance check
5. **Filter & Sort** - Keep segments with ≥60% overlap, sort by overlap percentage

## Usage Examples

### Basic Usage

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zwiftdataviewer/providers/climb_analysis_provider.dart';

// In your widget (ConsumerWidget or ConsumerStatefulWidget)
class ClimbAnalysisScreen extends ConsumerWidget {
  final int activityId;

  const ClimbAnalysisScreen({required this.activityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analysisAsyncValue = ref.watch(climbAnalysisProvider(activityId));

    return analysisAsyncValue.when(
      data: (analysis) {
        if (analysis == null) {
          return Text('No climb data available');
        }

        return Column(
          children: [
            Text('Found ${analysis.totalClimbs} climbs'),
            Text('Total elevation: ${analysis.totalElevationGain.toStringAsFixed(0)}m'),

            // Display climbs
            ...analysis.climbs.map((climbWithSegments) {
              final climb = climbWithSegments.climb;
              final bestMatch = climbWithSegments.bestMatch;

              return ListTile(
                title: Text('${climb.distance.toStringAsFixed(0)}m @ ${climb.avgGradient.toStringAsFixed(1)}%'),
                subtitle: bestMatch != null
                    ? Text('${bestMatch.name} (${bestMatch.climbCategoryLabel})')
                    : Text('No matching segment'),
              );
            }),
          ],
        );
      },
      loading: () => CircularProgressIndicator(),
      error: (error, stack) => Text('Error: $error'),
    );
  }
}
```

### Detailed Example with Statistics

```dart
// Display climb details
Widget buildClimbDetails(ClimbWithSegments climbWithSegments) {
  final climb = climbWithSegments.climb;

  return Card(
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Climb Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Distance: ${climb.distance.toStringAsFixed(0)}m'),
          Text('Elevation Gain: ${climb.elevationGain.toStringAsFixed(0)}m'),
          Text('Average Gradient: ${climb.avgGradient.toStringAsFixed(1)}%'),
          Text('Max Gradient: ${climb.maxGradient.toStringAsFixed(1)}%'),

          if (climbWithSegments.segments.isNotEmpty) ...[
            SizedBox(height: 16),
            Text('Matching Segments (${climbWithSegments.segments.length})',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ...climbWithSegments.segments.map((segment) {
              return Padding(
                padding: EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(segment.name, style: TextStyle(fontWeight: FontWeight.w600)),
                    Text('Category: ${segment.climbCategoryLabel}'),
                    Text('Overlap: ${segment.overlapPercentage.toStringAsFixed(1)}%'),
                    Text('${segment.distance.toStringAsFixed(0)}m @ ${segment.avgGrade.toStringAsFixed(1)}%'),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    ),
  );
}
```

### Force Re-Analysis

```dart
// Re-analyze an activity (clears cache and recalculates)
class ReanalyzeButton extends ConsumerWidget {
  final int activityId;

  const ReanalyzeButton({required this.activityId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () {
        // Invalidate the regular provider
        ref.invalidate(climbAnalysisProvider(activityId));

        // Trigger re-analysis
        ref.read(reanalyzeActivityProvider(activityId));
      },
      child: Text('Re-Analyze Climbs'),
    );
  }
}
```

### Check if Activity Has Been Analyzed

```dart
// Check before triggering analysis
Widget buildAnalyzeButton(int activityId, WidgetRef ref) {
  final hasAnalysisAsync = ref.watch(hasClimbAnalysisProvider(activityId));

  return hasAnalysisAsync.when(
    data: (hasAnalysis) {
      return ElevatedButton(
        onPressed: () {
          if (hasAnalysis) {
            // Show existing analysis
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => ClimbAnalysisScreen(activityId: activityId),
            ));
          } else {
            // Trigger new analysis
            ref.read(climbAnalysisProvider(activityId));
          }
        },
        child: Text(hasAnalysis ? 'View Climbs' : 'Analyze Climbs'),
      );
    },
    loading: () => CircularProgressIndicator(),
    error: (_, __) => Text('Error checking analysis status'),
  );
}
```

### Display Statistics

```dart
// Show overall statistics across all analyses
class ClimbStatisticsWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(climbAnalysisStatisticsProvider);

    return statsAsync.when(
      data: (stats) {
        return Column(
          children: [
            Text('Total Activities Analyzed: ${stats['total_activities'] ?? 0}'),
            Text('Total Climbs Detected: ${stats['total_climbs'] ?? 0}'),
            Text('Total Elevation Gain: ${(stats['total_elevation_gain'] ?? 0).toStringAsFixed(0)}m'),
            Text('Avg Climbs per Activity: ${(stats['avg_climbs_per_activity'] ?? 0).toStringAsFixed(1)}'),
          ],
        );
      },
      loading: () => CircularProgressIndicator(),
      error: (error, stack) => Text('Error loading statistics'),
    );
  }
}
```

### Direct Service Usage (Without Provider)

```dart
import 'package:zwiftdataviewer/services/activity_climb_analysis_service.dart';

// For background processing or custom workflows
Future<void> analyzeActivityDirectly(int activityId) async {
  final service = ActivityClimbAnalysisService();

  try {
    final analysis = await service.analyzeActivity(activityId);

    print('Detected ${analysis.totalClimbs} climbs');
    for (final climbWithSegments in analysis.climbs) {
      print('Climb: ${climbWithSegments.climb.elevationGain}m gain');
      for (final segment in climbWithSegments.segments) {
        print('  - ${segment.name} (${segment.overlapPercentage.toStringAsFixed(1)}% match)');
      }
    }
  } catch (e) {
    print('Error analyzing activity: $e');
  }
}
```

## Data Models

### DetectedClimb
```dart
class DetectedClimb {
  final int startIndex;        // Index in streams where climb starts
  final int endIndex;          // Index in streams where climb ends
  final double distance;       // Climb length (meters)
  final double elevationGain;  // Total height gained (meters)
  final double avgGradient;    // Average gradient (%)
  final double maxGradient;    // Steepest section (%)
  final List<LatLng> points;   // GPS track of climb
  final GeoBounds bounds;      // Geographic bounding box
}
```

### MatchedSegment
```dart
class MatchedSegment {
  final int segmentId;              // Strava segment ID
  final String name;                // Segment name
  final double overlapPercentage;   // Match quality (0-100%)
  final int? climbCategory;         // 0=HC, 1=Cat1, ... 4=Cat4
  final double distance;            // Segment distance (meters)
  final double avgGrade;            // Average gradient (%)
  final double elevationGain;       // Elevation difference (meters)
  final double? maxGrade;           // Maximum gradient (%)
  final String? polyline;           // Encoded polyline
}
```

### ActivityClimbAnalysis
```dart
class ActivityClimbAnalysis {
  final int activityId;                      // Strava activity ID
  final int totalClimbs;                     // Number of climbs detected
  final double totalElevationGain;           // Sum of all climb elevation gains
  final List<ClimbWithSegments> climbs;      // Climbs with matched segments
  final DateTime analyzedAt;                 // Timestamp of analysis

  // Helper properties
  List<ClimbWithSegments> get categorizedClimbs;  // Only climbs with categorized segments
  Map<String, dynamic> get statistics;            // Summary stats
}
```

## Database Schema

### SQLite (Local Cache)
```sql
CREATE TABLE climb_analysis (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  activity_id INTEGER NOT NULL UNIQUE,
  total_climbs INTEGER NOT NULL,
  total_elevation_gain REAL NOT NULL,
  analyzed_at TEXT NOT NULL,
  json_data TEXT NOT NULL,
  created_at TEXT DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_climb_analysis_activity_id ON climb_analysis(activity_id);
```

### Supabase (Cloud Storage)
```sql
CREATE TABLE zw_climb_analysis (
  id BIGSERIAL PRIMARY KEY,
  activity_id BIGINT NOT NULL,
  strava_athlete_id BIGINT NOT NULL,
  total_climbs INTEGER NOT NULL,
  total_elevation_gain REAL NOT NULL,
  analyzed_at TIMESTAMP WITH TIME ZONE NOT NULL,
  json_data JSONB NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(activity_id, strava_athlete_id)
);
```

See `/docs/supabase_climb_analysis_migration.sql` for full migration with RLS policies.

## Performance Considerations

### Caching Strategy
1. **SQLite First** - Check local cache (instant)
2. **Supabase Second** - Check cloud if online and authenticated (~100-500ms)
3. **Analyze Last** - Only analyze if no cache exists (~5-30 seconds depending on activity length)

### Rate Limiting
- **Strava API Limits**: 100 requests/15min, 1000/day
- **Service Implementation**:
  - Exponential backoff (1s, 2s, 4s)
  - 500ms delay between segment queries
  - Handles 429 (rate limit) with 60s wait

### Optimization Tips
- **Batch Analysis**: Analyze multiple activities during off-peak hours
- **Cache Invalidation**: Only re-analyze when necessary (e.g., after parameter changes)
- **Isolate Processing**: For very long activities (100+ km), consider running in an isolate

## Error Handling

### Common Errors

| Error | Cause | Solution |
|-------|-------|----------|
| **No elevation data** | Indoor/virtual activity | Gracefully return empty analysis |
| **401/403 from Strava** | Token expired | Prompt user to re-authenticate |
| **429 Rate Limit** | Too many requests | Wait 60s, implement request throttling |
| **No segments found** | Remote location or uncategorized climbs | Still show detected climbs |

### Best Practices
```dart
try {
  final analysis = await service.analyzeActivity(activityId);
  // Use analysis
} catch (e) {
  if (e.toString().contains('No valid Strava access token')) {
    // Redirect to login
  } else if (e.toString().contains('No internet connection')) {
    // Show offline message
  } else if (e.toString().contains('rate limit')) {
    // Show "try again later" message
  } else {
    // Generic error handling
  }
}
```

## Testing

### Manual Testing
```dart
// Test with a known climb-heavy activity
final testActivityId = 123456789; // Replace with real activity ID
ref.read(climbAnalysisProvider(testActivityId));
```

### Edge Cases to Test
1. **Flat activity** - Should return 0 climbs
2. **Indoor activity** - Should handle missing elevation gracefully
3. **Very long activity** - Ensure performance is acceptable
4. **Multiple climbs** - Verify merge logic works correctly
5. **Remote location** - Handle cases with no matching segments

## Troubleshooting

### No climbs detected when expected
- Check activity has elevation data (outdoor rides only)
- Verify climb meets minimum criteria (3%, 500m, 50m gain)
- Try lowering thresholds in service constants (for testing)

### Segments not matching
- Increase `overlapThreshold` to > 60% for stricter matches
- Decrease to < 60% for more lenient matches
- Check `segmentProximityMeters` (default 50m)

### Rate limiting issues
- Reduce analysis frequency
- Implement queue system for batch processing
- Cache segment data to reduce API calls

### Supabase sync failing
- Verify RLS policies are applied (run migration SQL)
- Check authentication status
- Ensure `strava_athlete_id` is correctly set

## Future Enhancements

Potential improvements:
- **UI Improvements**: Visual climb profile graphs, route map overlays
- **Advanced Filtering**: Filter climbs by category, difficulty, location
- **Leaderboards**: Compare climb performance across users
- **Notifications**: Alert when new categorized segments are completed
- **ML Integration**: Predict climb difficulty based on user performance history

## Support & Resources

- **Strava API Docs**: https://developers.strava.com/docs/reference/
- **Google Polyline Algorithm**: https://developers.google.com/maps/documentation/utilities/polylinealgorithm
- **Riverpod Docs**: https://riverpod.dev/

## File Reference

```
lib/
├── models/
│   └── climb_analysis.dart                 # Data models
├── services/
│   └── activity_climb_analysis_service.dart # Core analysis logic
├── providers/
│   └── climb_analysis_provider.dart        # Riverpod providers
├── utils/
│   ├── geospatial/
│   │   └── geospatial_utils.dart           # Polyline & distance calculations
│   ├── database/
│   │   ├── models/
│   │   │   └── climb_analysis_model.dart   # SQLite model
│   │   └── services/
│   │       └── climb_analysis_service.dart  # SQLite operations
│   └── supabase/
│       └── supabase_database_service.dart   # Cloud sync (methods added)
docs/
├── CLIMB_ANALYSIS_GUIDE.md                 # This file
└── supabase_climb_analysis_migration.sql   # Supabase setup
```
