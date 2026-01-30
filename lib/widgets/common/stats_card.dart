import 'package:flutter/material.dart';

/// A card widget for displaying multiple statistics in a consistent layout
///
/// Used in screens like route recommendations to show overview statistics.
class StatsCard extends StatelessWidget {
  final String title;
  final List<StatCardItem> items;
  final EdgeInsetsGeometry? padding;

  const StatsCard({
    super.key,
    required this.title,
    required this.items,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: padding ?? const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12.0),
            Row(
              children: items.map((item) => _buildStatItem(item)).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(StatCardItem item) {
    return Expanded(
      child: Column(
        children: [
          Text(
            item.value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: item.color,
            ),
          ),
          Text(
            item.label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

/// Data class for a single statistic item in a StatsCard
class StatCardItem {
  final String label;
  final String value;
  final Color color;

  const StatCardItem({
    required this.label,
    required this.value,
    required this.color,
  });
}
