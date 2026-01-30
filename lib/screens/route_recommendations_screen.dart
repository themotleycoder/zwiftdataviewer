import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zwiftdataviewer/models/route_recommendation.dart';
import 'package:zwiftdataviewer/providers/route_recommendations_provider.dart';
import 'package:zwiftdataviewer/screens/webviewscreen.dart';
import 'package:zwiftdataviewer/services/snackbar_service.dart';
import 'package:zwiftdataviewer/utils/theme.dart';
import 'package:zwiftdataviewer/utils/ui_helpers.dart';
import 'package:zwiftdataviewer/widgets/common/stats_card.dart';
import 'package:zwiftdataviewer/widgets/recommendations/recommendation_dialogs.dart';
import 'package:zwiftdataviewer/widgets/recommendations/recommendation_group.dart';

/// Screen displaying AI-generated route recommendations based on user performance
///
/// This screen shows personalized route recommendations using various algorithms:
/// - Performance-matched routes for current fitness level
/// - Progressive challenges for skill development
/// - Exploration suggestions for discovering new worlds
/// - Similar routes based on previous enjoyment
class RouteRecommendationsScreen extends ConsumerStatefulWidget {
  const RouteRecommendationsScreen({super.key});

  @override
  ConsumerState<RouteRecommendationsScreen> createState() =>
      _RouteRecommendationsScreenState();
}

enum RecommendationFilter {
  all('All', 'all'),
  performanceMatch('Perfect Match', 'performance_match'),
  progressiveChallenge('Next Challenge', 'progressive_challenge'),
  exploration('Explore', 'exploration'),
  similarRoutes('Similar', 'similar_routes');

  const RecommendationFilter(this.label, this.value);
  final String label;
  final String value;
}

// Provider for the selected filter
final recommendationFilterProvider =
    StateProvider<RecommendationFilter>((ref) => RecommendationFilter.all);

class _RouteRecommendationsScreenState
    extends ConsumerState<RouteRecommendationsScreen> {
  final bool _showOnlyUnviewed = false;

  @override
  Widget build(BuildContext context) {
    final recommendationsAsync = ref.watch(routeRecommendationsProvider);

    return Column(
      children: [
        Expanded(
          child: recommendationsAsync.when(
            data: (recommendations) =>
                _buildRecommendationsList(recommendations),
            loading: () => UIHelpers.buildLoadingIndicator(),
            error: (error, stackTrace) => _buildErrorState(error),
          ),
        ),
      ],
    );
  }

  // Public method to show regenerate dialog - can be called from parent
  void showRegenerateDialog(BuildContext context) {
    _showRegenerateDialog(context);
  }

  Widget _buildRecommendationsList(
      List<RouteRecommendation> allRecommendations) {
    final selectedFilter = ref.watch(recommendationFilterProvider);

    // Apply filters
    var filteredRecommendations = allRecommendations.where((rec) {
      // Filter by type
      if (selectedFilter.value != 'all' &&
          rec.recommendationType != selectedFilter.value) {
        return false;
      }

      // Filter by viewed status
      if (_showOnlyUnviewed && rec.isViewed) {
        return false;
      }

      return true;
    }).toList();

    if (filteredRecommendations.isEmpty) {
      return _buildEmptyState();
    }

    // Group recommendations by type for better organization
    final groupedRecommendations = <String, List<RouteRecommendation>>{};
    for (final rec in filteredRecommendations) {
      groupedRecommendations
          .putIfAbsent(rec.recommendationType, () => [])
          .add(rec);
    }

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        if (selectedFilter == RecommendationFilter.all) ...[
          _buildStatsCard(allRecommendations),
          const SizedBox(height: 16.0),
        ],
        ...groupedRecommendations.entries.map((entry) {
          return _buildRecommendationGroup(entry.key, entry.value);
        }),
      ],
    );
  }

  Widget _buildStatsCard(List<RouteRecommendation> recommendations) {
    final highConfidenceCount =
        recommendations.where((r) => r.confidenceScore >= 0.8).length;
    final newCount = recommendations.where((r) => !r.isViewed).length;
    final completedCount = recommendations.where((r) => r.isCompleted).length;

    return StatsCard(
      title: 'Recommendation Overview',
      items: [
        StatCardItem(
          label: 'Total',
          value: recommendations.length.toString(),
          color: zdvMidBlue,
        ),
        StatCardItem(
          label: 'High Confidence',
          value: highConfidenceCount.toString(),
          color: Colors.green,
        ),
        StatCardItem(
          label: 'New',
          value: newCount.toString(),
          color: zdvOrange,
        ),
        StatCardItem(
          label: 'Completed',
          value: completedCount.toString(),
          color: Colors.grey,
        ),
      ],
    );
  }

  Widget _buildRecommendationGroup(
      String type, List<RouteRecommendation> recommendations) {
    return RecommendationGroup(
      type: type,
      recommendations: recommendations,
      onTap: _onRecommendationTapped,
      onMarkAsViewed: _markAsCompleted,
      onMarkAsCompleted: _markAsCompleted,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.route_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16.0),
          Text(
            _getEmptyStateMessage(),
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16.0),
          Column(
            children: [
              ElevatedButton.icon(
                onPressed: () => _generateNewRecommendations(),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate AI Recommendations'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: zdvOrange,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 8.0),
              ElevatedButton.icon(
                onPressed: () => _generateFromExistingRoutes(),
                icon: const Icon(Icons.route),
                label: const Text('Use My Route Data'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: zdvMidBlue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16.0),
          const Text(
            'Failed to load recommendations',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 8.0),
          Text(
            error.toString(),
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16.0),
          ElevatedButton.icon(
            onPressed: () => ref.refresh(routeRecommendationsProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  String _getEmptyStateMessage() {
    final selectedFilter = ref.watch(recommendationFilterProvider);

    if (_showOnlyUnviewed) {
      return 'No new recommendations available.\nCheck back after completing some routes!';
    }
    if (selectedFilter != RecommendationFilter.all) {
      return 'No recommendations found for this category.\nTry adjusting your filters.';
    }
    return 'No recommendations available yet.\nComplete some routes to get personalized suggestions!';
  }

  void _onRecommendationTapped(RouteRecommendation recommendation) {
    final route = recommendation.routeData;

    // Navigate to route details in browser
    if (route != null && route.url != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WebViewScreen(
            url: route.url!,
            title: '${route.world}: ${route.routeName}',
          ),
        ),
      );

      // Mark as viewed
      if (!recommendation.isViewed) {
        _markAsViewed(recommendation);
      }
    } else {
      // Show error if route data is missing
      SnackbarService.showError(context, 'Route details not available');
    }
  }

  void _markAsViewed(RouteRecommendation recommendation) {
    ref
        .read(routeRecommendationsProvider.notifier)
        .markAsViewed(recommendation.id!);
  }

  void _markAsCompleted(RouteRecommendation recommendation) {
    ref
        .read(routeRecommendationsProvider.notifier)
        .markAsCompleted(recommendation.id!);
  }

  void _generateNewRecommendations() async {
    try {
      await ref
          .read(routeRecommendationsProvider.notifier)
          .generateNewRecommendations();
      if (mounted) {
        SnackbarService.showSuccess(context, 'AI recommendations generated!');
      }
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(
            context, 'Failed to generate AI recommendations: $e');
      }
    }
  }

  void _generateFromExistingRoutes() async {
    try {
      await ref
          .read(routeRecommendationsProvider.notifier)
          .generateRecommendationsFromAvailableRoutes();
      if (mounted) {
        SnackbarService.showSuccess(
            context, 'Route recommendations generated from your data!');
      }
    } catch (e) {
      if (mounted) {
        SnackbarService.showError(
            context, 'Failed to generate recommendations: $e');
      }
    }
  }

  void _showRegenerateDialog(BuildContext context) {
    RecommendationDialogs.showRegenerateDialog(
      context: context,
      onGenerateAI: _generateNewRecommendations,
      onGenerateFromRoutes: _generateFromExistingRoutes,
    );
  }
}
