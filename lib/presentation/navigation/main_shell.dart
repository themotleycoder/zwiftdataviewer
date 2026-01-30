// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_strava_api/flutter_strava_api.dart';

import 'package:go_router/go_router.dart';
import 'package:zwiftdataviewer/appkeys.dart';
import 'package:zwiftdataviewer/delegates/activitysearchdelegate.dart';
import 'package:zwiftdataviewer/models/routedata.dart' as models;
import 'package:zwiftdataviewer/presentation/navigation/app_router.dart';
import 'package:zwiftdataviewer/providers/route_recommendations_provider.dart';
import 'package:zwiftdataviewer/providers/routedataprovider.dart';
import 'package:zwiftdataviewer/providers/segment_count_provider.dart';
import 'package:zwiftdataviewer/screens/route_recommendations_screen.dart';
import 'package:zwiftdataviewer/utils/theme.dart';
import 'package:zwiftdataviewer/utils/ui_helpers.dart';
import 'package:zwiftdataviewer/widgets/activitieslistview.dart';
import 'package:zwiftdataviewer/widgets/connectivity_status_widget.dart';
import 'package:zwiftdataviewer/widgets/filterdatebutton.dart';

/// Shell widget that provides drawer navigation for all main screens
class MainShell extends ConsumerWidget {
  final Widget child;
  final String currentPath;

  const MainShell({
    super.key,
    required this.child,
    required this.currentPath,
  });

  int get currentIndex => NavIndex.fromPath(currentPath);

  String _getTitle() {
    switch (currentIndex) {
      case 0:
        return 'Home';
      case 1:
        return 'Activities';
      case 2:
        return 'Statistics';
      case 3:
        return 'Routes';
      case 4:
        return 'AI Routes';
      case 5:
        return 'Calendars';
      case 6:
        return 'Segments';
      case 7:
        return 'Settings';
      default:
        return 'Zwift Data Viewer';
    }
  }

  List<Widget> _getActions(
      BuildContext context, WidgetRef ref, List<SummaryActivity> activityData) {
    List<Widget> actions = [];

    // Activities tab - search action
    if (currentIndex == 1) {
      actions.add(
        IconButton(
          onPressed: () {
            showSearch(
                context: context,
                delegate: ActivitySearch(activityData.reversed.toList()));
          },
          icon: const Icon(Icons.search, color: Colors.black),
        ),
      );
    }

    // Statistics tab - date filter action
    if (currentIndex == 2) {
      actions.add(
        const FilterDateButton(isActive: true),
      );
    }

    // AI Routes tab - filter and regenerate actions
    if (currentIndex == 4) {
      actions.add(
        IconButton(
          onPressed: () => _showFilterMenu(context, ref),
          icon: const Icon(Icons.filter_list, color: Colors.black),
          tooltip: 'Filter recommendations',
        ),
      );
      actions.add(
        IconButton(
          onPressed: () => _showRegenerateDialog(context, ref),
          icon: const Icon(Icons.refresh, color: Colors.black),
          tooltip: 'Regenerate recommendations',
        ),
      );
    }

    return actions;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<SummaryActivity>> activityList =
        ref.watch(combinedActivitiesProvider);

    return Scaffold(
      appBar: activityList.when(
        data: (activityData) => UIHelpers.buildAppBar(
          _getTitle(),
          actions: _getActions(context, ref, activityData),
        ),
        error: (error, stackTrace) => UIHelpers.buildAppBar(_getTitle()),
        loading: () => UIHelpers.buildAppBar(_getTitle()),
      ),
      drawer: _buildDrawer(context, ref),
      body: Column(
        children: [
          const ConnectivityBanner(),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<SummaryActivity>> activityList =
        ref.watch(combinedActivitiesProvider);

    final AsyncValue<Map<int, List<models.RouteData>>> routeDataState =
        ref.watch(routeDataProvider);

    final AsyncValue<int> segmentCountState = ref.watch(segmentCountProvider);

    final int unviewedRecommendationsCount =
        ref.watch(unviewedRecommendationsCountProvider);

    return NavigationDrawer(
      key: AppKeys.tabs,
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        // Navigate using GoRouter
        context.go(NavIndex.toPath(index));
        Navigator.pop(context); // Close drawer after selection
      },
      children: [
        // Drawer header
        DrawerHeader(
          decoration: const BoxDecoration(
            color: zdvMidBlue,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              const SizedBox(height: 8),
              Text(
                'Zwift Data Viewer',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ),

        // Home
        const NavigationDrawerDestination(
          icon: Icon(Icons.home),
          label: Text('Home'),
        ),

        // Activities
        activityList.when(
          data: (activityData) => NavigationDrawerDestination(
            icon: Badge(
              backgroundColor: zdvmYellow[100],
              label: Text(activityData.length.toString()),
              child: const Icon(Icons.list, key: AppKeys.activitiesTab),
            ),
            label: const Text('Activities'),
          ),
          loading: () => NavigationDrawerDestination(
            icon: Badge(
              backgroundColor: zdvmYellow[100],
              label: const Text('0'),
              child: const Icon(Icons.list, key: AppKeys.activitiesTab),
            ),
            label: const Text('Activities'),
          ),
          error: (error, stackTrace) {
            debugPrint('Error loading activities: $error');
            return NavigationDrawerDestination(
              icon: Badge(
                backgroundColor: Colors.red[100],
                label: const Icon(Icons.error_outline,
                    size: 10, color: Colors.red),
                child: const Icon(Icons.list, key: AppKeys.activitiesTab),
              ),
              label: const Text('Activities'),
            );
          },
        ),

        // Statistics
        const NavigationDrawerDestination(
          icon: Icon(Icons.show_chart, key: AppKeys.statsTab),
          label: Text('Statistics'),
        ),

        // Routes
        routeDataState.when(
          data: (routeData) => NavigationDrawerDestination(
            icon: Badge(
              backgroundColor: zdvmYellow[100],
              label: Text(routeData.values
                  .fold<int>(0, (sum, list) => sum + list.length)
                  .toString()),
              child: const Icon(Icons.route, key: AppKeys.routesTab),
            ),
            label: const Text('Routes'),
          ),
          error: (error, stackTrace) {
            debugPrint('Error loading routes: $error');
            return const NavigationDrawerDestination(
              icon: Icon(Icons.route, key: AppKeys.routesTab),
              label: Text('Routes'),
            );
          },
          loading: () => const NavigationDrawerDestination(
            icon: Icon(Icons.route, key: AppKeys.routesTab),
            label: Text('Routes'),
          ),
        ),

        // AI Routes
        NavigationDrawerDestination(
          icon: Badge(
            backgroundColor: zdvOrange,
            isLabelVisible: unviewedRecommendationsCount > 0,
            label: Text(
              unviewedRecommendationsCount.toString(),
              style: const TextStyle(color: Colors.white, fontSize: 10),
            ),
            child: const Icon(Icons.auto_awesome),
          ),
          label: const Text('AI Routes'),
        ),

        // Calendars
        const NavigationDrawerDestination(
          icon: Icon(Icons.calendar_today, key: AppKeys.calendarTab),
          label: Text('Calendars'),
        ),

        // Segments
        segmentCountState.when(
          data: (count) => NavigationDrawerDestination(
            icon: Badge(
              backgroundColor: zdvmYellow[100],
              label: Text(count.toString()),
              child: const Icon(Icons.landscape, key: AppKeys.segmentsTab),
            ),
            label: const Text('Segments'),
          ),
          loading: () => const NavigationDrawerDestination(
            icon: Icon(Icons.landscape, key: AppKeys.segmentsTab),
            label: Text('Segments'),
          ),
          error: (error, stackTrace) {
            debugPrint('Error loading segment count: $error');
            return const NavigationDrawerDestination(
              icon: Icon(Icons.landscape, key: AppKeys.segmentsTab),
              label: Text('Segments'),
            );
          },
        ),

        // Settings
        const NavigationDrawerDestination(
          icon: Icon(Icons.settings, key: AppKeys.settingsTab),
          label: Text('Settings'),
        ),
      ],
    );
  }

  void _showFilterMenu(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.read(recommendationFilterProvider);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Recommendations'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: RecommendationFilter.values.map((filter) {
            return RadioListTile<RecommendationFilter>(
              title: Text(filter.label),
              value: filter,
              groupValue: currentFilter,
              onChanged: (RecommendationFilter? value) {
                if (value != null) {
                  ref.read(recommendationFilterProvider.notifier).state = value;
                  Navigator.pop(context);
                }
              },
              activeColor: zdvOrange,
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showRegenerateDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Regenerate Recommendations'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Choose how to generate new recommendations:'),
            SizedBox(height: 16.0),
            Text(
              '- AI Recommendations: Uses Google Gemini AI to analyze your performance',
              style: TextStyle(fontSize: 13),
            ),
            SizedBox(height: 8.0),
            Text(
              '- From Route Data: Uses algorithmic analysis without AI',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _generateFromExistingRoutes(context, ref);
            },
            child: const Text('From Route Data'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _generateNewRecommendations(context, ref);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: zdvOrange,
              foregroundColor: Colors.white,
            ),
            child: const Text('AI Recommendations'),
          ),
        ],
      ),
    );
  }

  void _generateNewRecommendations(BuildContext context, WidgetRef ref) async {
    try {
      await ref
          .read(routeRecommendationsProvider.notifier)
          .generateNewRecommendations();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('AI recommendations generated!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate AI recommendations: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _generateFromExistingRoutes(BuildContext context, WidgetRef ref) async {
    try {
      await ref
          .read(routeRecommendationsProvider.notifier)
          .generateRecommendationsFromAvailableRoutes();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Route recommendations generated from your data!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate recommendations: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
