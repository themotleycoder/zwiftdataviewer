import 'package:flutter/material.dart';

/// A reusable widget for displaying a statistic with an icon, value, and label
///
/// Commonly used in climb profiles, route recommendations, and other screens
/// that display statistical information in a consistent format.
class StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color? iconColor;
  final Color? valueColor;
  final Color? labelColor;
  final double iconSize;
  final double valueFontSize;
  final double labelFontSize;

  const StatItem({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.iconColor,
    this.valueColor,
    this.labelColor,
    this.iconSize = 20,
    this.valueFontSize = 16,
    this.labelFontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: iconSize,
          color: iconColor ?? Colors.grey[700],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: valueFontSize,
            fontWeight: FontWeight.bold,
            color: valueColor ?? Colors.black87,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: labelFontSize,
            color: labelColor ?? Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
