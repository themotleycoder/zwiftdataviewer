import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zwiftdataviewer/utils/conversions.dart';
import 'package:zwiftdataviewer/widgets/common/stat_item.dart';

/// Stats row component for climb profile displaying key metrics
///
/// Shows distance, elevation gain, average grade, and optionally time
/// using consistent StatItem widgets with unit conversions.
class ClimbProfileStats extends ConsumerWidget {
  final double distance; // in meters
  final double elevationGain; // in meters
  final double averageGrade; // percentage
  final String? timeString;

  const ClimbProfileStats({
    super.key,
    required this.distance,
    required this.elevationGain,
    required this.averageGrade,
    this.timeString,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Map<String, String> units = Conversions.units(ref);
    final displayDistance = Conversions.metersToDistance(ref, distance);
    final displayElevation = Conversions.metersToHeight(ref, elevationGain);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          StatItem(
            icon: Icons.straighten,
            value: '${displayDistance.toStringAsFixed(2)}${units['distance']!}',
            label: 'Distance',
          ),
          StatItem(
            icon: Icons.arrow_upward,
            value: '${displayElevation.toStringAsFixed(0)}${units['height']}',
            label: 'Elevation',
          ),
          StatItem(
            icon: Icons.trending_up,
            value: '${averageGrade.toStringAsFixed(1)}%',
            label: 'Avg Grade',
          ),
          if (timeString != null)
            StatItem(
              icon: Icons.timer,
              value: timeString!,
              label: 'Time',
            ),
        ],
      ),
    );
  }
}
