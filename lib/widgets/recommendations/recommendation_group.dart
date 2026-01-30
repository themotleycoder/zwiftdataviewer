import 'package:flutter/material.dart';
import 'package:zwiftdataviewer/models/route_recommendation.dart';
import 'package:zwiftdataviewer/utils/theme.dart';
import 'package:zwiftdataviewer/widgets/route_recommendation_card.dart';

/// Widget for displaying a group of recommendations of the same type
///
/// Shows a header with type icon, name, and count badge, followed by
/// a list of recommendation cards sorted by priority score.
class RecommendationGroup extends StatelessWidget {
  final String type;
  final List<RouteRecommendation> recommendations;
  final void Function(RouteRecommendation) onTap;
  final void Function(RouteRecommendation) onMarkAsViewed;
  final void Function(RouteRecommendation) onMarkAsCompleted;

  const RecommendationGroup({
    super.key,
    required this.type,
    required this.recommendations,
    required this.onTap,
    required this.onMarkAsViewed,
    required this.onMarkAsCompleted,
  });

  @override
  Widget build(BuildContext context) {
    // Sort by priority score
    final sortedRecommendations = [...recommendations]
      ..sort((a, b) => b.priorityScore.compareTo(a.priorityScore));

    final typeDisplayName =
        sortedRecommendations.first.recommendationTypeDisplayName;
    final typeIcon = sortedRecommendations.first.recommendationIcon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(typeIcon, typeDisplayName),
        ...sortedRecommendations.map((rec) => Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: RouteRecommendationCard(
                recommendation: rec,
                onTap: () => onTap(rec),
                onMarkAsViewed: () => onMarkAsViewed(rec),
                onMarkAsCompleted: () => onMarkAsCompleted(rec),
              ),
            )),
        const SizedBox(height: 16.0),
      ],
    );
  }

  Widget _buildHeader(String icon, String displayName) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text(
            icon,
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              displayName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8.0),
          _buildCountBadge(),
        ],
      ),
    );
  }

  Widget _buildCountBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
      decoration: BoxDecoration(
        color: zdvOrange.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Text(
        '${recommendations.length}',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
