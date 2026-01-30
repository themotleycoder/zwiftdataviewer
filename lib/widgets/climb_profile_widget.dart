import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zwiftdataviewer/utils/climb_colors.dart';
import 'package:zwiftdataviewer/widgets/climb_profile/climb_profile_header.dart';
import 'package:zwiftdataviewer/widgets/climb_profile/climb_profile_stats.dart';

/// A widget that renders a 2D elevation profile of a climb segment
/// Similar to classic climb profile visualizations
class ClimbProfileWidget extends ConsumerWidget {
  final String segmentName;
  final double distance; // in meters
  final double elevationGain; // in meters
  final double averageGrade; // percentage
  final double? maxGrade; // percentage (optional)
  final String? timeString;
  final bool isPR;
  final List<double>?
      elevationData; // Elevation points throughout the climb (optional)
  final List<double>?
      gradientData; // Gradient points throughout the climb (optional)

  const ClimbProfileWidget({
    super.key,
    required this.segmentName,
    required this.distance,
    required this.elevationGain,
    required this.averageGrade,
    this.maxGrade,
    this.timeString,
    this.isPR = false,
    this.elevationData,
    this.gradientData,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with segment name and PR badge
          ClimbProfileHeader(
            segmentName: segmentName,
            averageGrade: averageGrade,
            isPR: isPR,
          ),

          // Climb profile visualization
          SizedBox(
            height: 200,
            child: CustomPaint(
              painter: ClimbProfilePainter(
                distance: distance,
                elevationGain: elevationGain,
                averageGrade: averageGrade,
                maxGrade: maxGrade,
                elevationData: elevationData,
                gradientData: gradientData,
              ),
              child: Container(),
            ),
          ),

          // Stats row
          ClimbProfileStats(
            distance: distance,
            elevationGain: elevationGain,
            averageGrade: averageGrade,
            timeString: timeString,
          ),
        ],
      ),
    );
  }
}

/// Custom painter that draws the elevation profile
class ClimbProfilePainter extends CustomPainter {
  final double distance; // meters
  final double elevationGain; // meters
  final double averageGrade; // percentage
  final double? maxGrade;
  final List<double>? elevationData; // Actual elevation points
  final List<double>? gradientData; // Actual gradient points

  ClimbProfilePainter({
    required this.distance,
    required this.elevationGain,
    required this.averageGrade,
    this.maxGrade,
    this.elevationData,
    this.gradientData,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw background
    final bgPaint = Paint()..color = Colors.grey[100]!;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Determine if we have actual elevation data or need to generate synthetic data
    final bool hasRealData = elevationData != null && elevationData!.isNotEmpty;

    List<_ElevationPoint> points;

    if (hasRealData) {
      // Use real elevation and gradient data
      points = _createPointsFromData();
    } else {
      // Generate synthetic elevation profile with varying gradients
      points = _generateSyntheticProfile();
    }

    // Draw the profile with gradient-colored sections
    _drawGradientColoredProfile(canvas, size, points);

    // Draw grid lines
    _drawGridLines(canvas, size);

    // Draw start and finish markers
    //_drawMarker(canvas, size, 0, 'START', Colors.green[700]!);
    //_drawMarker(canvas, size, size.width, 'FINISH', Colors.red[700]!);
  }

  /// Creates elevation points from actual stream data
  List<_ElevationPoint> _createPointsFromData() {
    if (elevationData == null || elevationData!.isEmpty) {
      return _generateSyntheticProfile();
    }

    final points = <_ElevationPoint>[];
    final minElevation = elevationData!.reduce((a, b) => a < b ? a : b);

    for (int i = 0; i < elevationData!.length; i++) {
      final normalizedElevation = elevationData![i] - minElevation;
      final gradient = (gradientData != null && i < gradientData!.length)
          ? gradientData![i]
          : averageGrade;

      points.add(_ElevationPoint(
        elevation: normalizedElevation,
        gradient: gradient,
      ));
    }

    return points;
  }

  /// Generates synthetic elevation profile with varying gradients for visual effect
  /// Creates a realistic stepped/blocky profile like real Zwift segments
  List<_ElevationPoint> _generateSyntheticProfile() {
    // Create sections with consistent gradients (like real terrain)
    // Each section maintains the same gradient for a distance, creating the blocky look
    const numSections = 15; // Number of distinct gradient sections
    const pointsPerSection =
        15; // Points within each section (for smooth rendering)

    final points = <_ElevationPoint>[];

    // Use maxGrade if available, otherwise estimate it
    final peakGrade = maxGrade ?? (averageGrade * 1.7);

    double currentElevation = 0.0;

    // Generate distinct gradient sections
    final sectionGradients = <double>[];
    for (int s = 0; s < numSections; s++) {
      final sectionProgress = s / numSections;

      // Create varying gradients across the climb
      double sectionGradient;

      // Determine gradient pattern based on position in climb
      if (sectionProgress < 0.15) {
        // Easier start
        sectionGradient = averageGrade * (0.6 + _pseudoRandom(s) * 0.3);
      } else if (sectionProgress < 0.3) {
        // Building up
        sectionGradient = averageGrade * (0.9 + _pseudoRandom(s) * 0.4);
      } else if (sectionProgress < 0.5) {
        // Approaching peak - steeper sections
        sectionGradient = averageGrade * (1.2 + _pseudoRandom(s) * 0.5);
      } else if (sectionProgress < 0.65) {
        // Peak difficulty zone
        sectionGradient = peakGrade * (0.85 + _pseudoRandom(s) * 0.25);
      } else if (sectionProgress < 0.8) {
        // Slight reprieve
        sectionGradient = averageGrade * (0.8 + _pseudoRandom(s) * 0.4);
      } else {
        // Final push - variable
        sectionGradient = averageGrade * (0.9 + _pseudoRandom(s) * 0.6);
      }

      // Round to nearest 0.5% for more realistic looking sections
      sectionGradient = (sectionGradient * 2).round() / 2.0;

      // Clamp to reasonable range
      sectionGradient = sectionGradient.clamp(1.0, peakGrade * 1.15);

      sectionGradients.add(sectionGradient);
    }

    // Now create points for each section
    for (int s = 0; s < numSections; s++) {
      final sectionGradient = sectionGradients[s];

      // Create multiple points per section with the SAME gradient
      // This creates the flat/blocky sections
      for (int p = 0; p < pointsPerSection; p++) {
        if (points.isNotEmpty) {
          final segmentDistance = distance / (numSections * pointsPerSection);
          final elevationChange = (sectionGradient / 100.0) * segmentDistance;
          currentElevation += elevationChange;
        }

        points.add(_ElevationPoint(
          elevation: currentElevation,
          gradient: sectionGradient, // Same gradient for entire section
        ));
      }
    }

    // Normalize elevations to match the target elevation gain
    final actualGain = currentElevation;
    if (actualGain > 0) {
      final scale = elevationGain / actualGain;
      for (var point in points) {
        point.elevation *= scale;
      }
    }

    return points;
  }

  /// Pseudo-random number generator for consistent variation
  double _pseudoRandom(int seed) {
    // Simple pseudo-random based on seed
    final a = (seed * 1103515245 + 12345) & 0x7fffffff;
    return (a % 1000) / 1000.0 - 0.5; // Returns -0.5 to 0.5
  }

  /// Draws the elevation profile with sections colored by gradient
  void _drawGradientColoredProfile(
      Canvas canvas, Size size, List<_ElevationPoint> points) {
    if (points.isEmpty) return;

    final margin = size.height * 0.1;
    final availableHeight = size.height - (margin * 2);
    final maxElevation =
        points.map((p) => p.elevation).reduce((a, b) => a > b ? a : b);

    // Draw filled sections with gradient-based colors
    for (int i = 0; i < points.length - 1; i++) {
      final progress1 = i / (points.length - 1);
      final progress2 = (i + 1) / (points.length - 1);

      final x1 = progress1 * size.width;
      final x2 = progress2 * size.width;

      final y1 = size.height -
          margin -
          (points[i].elevation / maxElevation) * availableHeight;
      final y2 = size.height -
          margin -
          (points[i + 1].elevation / maxElevation) * availableHeight;

      // Get color based on gradient at this section
      final sectionGradient = (points[i].gradient + points[i + 1].gradient) / 2;
      final sectionColor = ClimbColors.getGradeColor(sectionGradient);

      // Create path for this section
      final sectionPath = Path()
        ..moveTo(x1, y1)
        ..lineTo(x2, y2)
        ..lineTo(x2, size.height)
        ..lineTo(x1, size.height)
        ..close();

      // Fill with gradient from section color to transparent at bottom
      // Make colors more vivid and saturated for better differentiation
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            sectionColor.withValues(alpha: 0.95),
            sectionColor.withValues(alpha: 0.75),
            sectionColor.withValues(alpha: 0.45),
            sectionColor.withValues(alpha: 0.2),
            Colors.grey[200]!.withValues(alpha: 0.05),
          ],
          stops: const [0.0, 0.3, 0.6, 0.85, 1.0],
        ).createShader(Rect.fromLTRB(x1, y1, x2, size.height));

      canvas.drawPath(sectionPath, paint);
    }

    // Draw outline on top
    final outlinePath = Path();
    for (int i = 0; i < points.length; i++) {
      final progress = i / (points.length - 1);
      final x = progress * size.width;
      final y = size.height -
          margin -
          (points[i].elevation / maxElevation) * availableHeight;

      if (i == 0) {
        outlinePath.moveTo(x, y);
      } else {
        outlinePath.lineTo(x, y);
      }
    }

    final outlinePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(outlinePath, outlinePaint);
  }

  /// Draws grid lines for reference
  void _drawGridLines(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.grey[400]!.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    for (int i = 1; i < 4; i++) {
      final y = (i / 4) * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  // ignore: unused_element
  void _drawMarker(
      Canvas canvas, Size size, double x, String label, Color color) {
    // Draw vertical line
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(x, size.height * 0.2),
      Offset(x, size.height - 20),
      linePaint,
    );

    // Draw label background
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();

    final labelX = x == 0 ? 4.0 : x - textPainter.width - 4;
    final labelY = size.height - 30.0;

    final labelRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(labelX - 4, labelY - 2, textPainter.width + 8,
          textPainter.height + 4),
      const Radius.circular(4),
    );

    final labelBgPaint = Paint()..color = color;
    canvas.drawRRect(labelRect, labelBgPaint);

    textPainter.paint(canvas, Offset(labelX, labelY));
  }

  @override
  bool shouldRepaint(covariant ClimbProfilePainter oldDelegate) {
    // Repaint if any of the key data changes
    return oldDelegate.distance != distance ||
        oldDelegate.elevationGain != elevationGain ||
        oldDelegate.averageGrade != averageGrade ||
        oldDelegate.maxGrade != maxGrade ||
        oldDelegate.elevationData != elevationData ||
        oldDelegate.gradientData != gradientData;
  }
}

/// Helper class to store elevation and gradient data points
class _ElevationPoint {
  double elevation;
  final double gradient;

  _ElevationPoint({
    required this.elevation,
    required this.gradient,
  });
}
