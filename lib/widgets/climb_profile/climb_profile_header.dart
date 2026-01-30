import 'package:flutter/material.dart';
import 'package:zwiftdataviewer/utils/climb_colors.dart';

/// Header component for climb profile displaying segment name and PR badge
///
/// Shows the segment name with a color-coded background based on difficulty,
/// and an optional PR (Personal Record) badge.
class ClimbProfileHeader extends StatelessWidget {
  final String segmentName;
  final double averageGrade;
  final bool isPR;

  const ClimbProfileHeader({
    super.key,
    required this.segmentName,
    required this.averageGrade,
    this.isPR = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ClimbColors.getGradeColor(averageGrade),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(12),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              segmentName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isPR) _buildPRBadge(),
        ],
      ),
    );
  }

  Widget _buildPRBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, size: 14, color: Colors.white),
          SizedBox(width: 4),
          Text(
            'PR',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
