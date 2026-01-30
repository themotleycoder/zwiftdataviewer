import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zwiftdataviewer/presentation/navigation/main_shell.dart';
import 'package:zwiftdataviewer/screens/allstats/allstatsrootscreen.dart';
import 'package:zwiftdataviewer/screens/calendars/allcalendarsrootscreen.dart';
import 'package:zwiftdataviewer/screens/dashboard_home_screen.dart';
import 'package:zwiftdataviewer/screens/ridedetailscreen.dart';
import 'package:zwiftdataviewer/screens/route_recommendations_screen.dart';
import 'package:zwiftdataviewer/screens/routesscreen.dart';
import 'package:zwiftdataviewer/screens/segments/segment_detail_screen.dart';
import 'package:zwiftdataviewer/screens/segments/segments_screen.dart';
import 'package:zwiftdataviewer/screens/settingscreen.dart';
import 'package:zwiftdataviewer/widgets/activitieslistview.dart';

/// Route names for type-safe navigation
class AppRouteNames {
  static const home = 'home';
  static const activities = 'activities';
  static const statistics = 'statistics';
  static const routes = 'routes';
  static const aiRoutes = 'aiRoutes';
  static const calendars = 'calendars';
  static const segments = 'segments';
  static const settings = 'settings';
  static const activityDetail = 'activityDetail';
  static const segmentDetail = 'segmentDetail';
}

/// Route paths
class AppRoutePaths {
  static const home = '/';
  static const activities = '/activities';
  static const statistics = '/statistics';
  static const routes = '/routes';
  static const aiRoutes = '/ai-routes';
  static const calendars = '/calendars';
  static const segments = '/segments';
  static const settings = '/settings';
  static const activityDetail = '/activity/:activityId';
  static const segmentDetail = '/segment/:segmentId';
}

/// Navigation index mapping (for drawer selection)
/// Maps route paths to drawer indices
class NavIndex {
  static const Map<String, int> pathToIndex = {
    AppRoutePaths.home: 0,
    AppRoutePaths.activities: 1,
    AppRoutePaths.statistics: 2,
    AppRoutePaths.routes: 3,
    AppRoutePaths.aiRoutes: 4,
    AppRoutePaths.calendars: 5,
    AppRoutePaths.segments: 6,
    AppRoutePaths.settings: 7,
  };

  static const List<String> indexToPath = [
    AppRoutePaths.home,
    AppRoutePaths.activities,
    AppRoutePaths.statistics,
    AppRoutePaths.routes,
    AppRoutePaths.aiRoutes,
    AppRoutePaths.calendars,
    AppRoutePaths.segments,
    AppRoutePaths.settings,
  ];

  static int fromPath(String path) => pathToIndex[path] ?? 0;
  static String toPath(int index) => indexToPath[index];
}

/// GoRouter provider for navigation
final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutePaths.home,
    debugLogDiagnostics: true,
    routes: [
      // Shell route wraps all main screens with the drawer navigation
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(
            currentPath: state.uri.path,
            child: child,
          );
        },
        routes: [
          // Home/Dashboard
          GoRoute(
            path: AppRoutePaths.home,
            name: AppRouteNames.home,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: DashboardHomeScreen(),
            ),
          ),
          // Activities list
          GoRoute(
            path: AppRoutePaths.activities,
            name: AppRouteNames.activities,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ActivitiesListView(),
            ),
          ),
          // Statistics
          GoRoute(
            path: AppRoutePaths.statistics,
            name: AppRouteNames.statistics,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AllStatsRootScreen(),
            ),
          ),
          // Routes
          GoRoute(
            path: AppRoutePaths.routes,
            name: AppRouteNames.routes,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: RoutesScreen(),
            ),
          ),
          // AI Route Recommendations
          GoRoute(
            path: AppRoutePaths.aiRoutes,
            name: AppRouteNames.aiRoutes,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: RouteRecommendationsScreen(),
            ),
          ),
          // Calendars
          GoRoute(
            path: AppRoutePaths.calendars,
            name: AppRouteNames.calendars,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AllCalendarsRootScreen(),
            ),
          ),
          // Segments
          GoRoute(
            path: AppRoutePaths.segments,
            name: AppRouteNames.segments,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SegmentsScreen(),
            ),
          ),
          // Settings
          GoRoute(
            path: AppRoutePaths.settings,
            name: AppRouteNames.settings,
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsScreen(),
            ),
          ),
        ],
      ),
      // Activity Detail - outside shell for full-screen experience
      GoRoute(
        path: AppRoutePaths.activityDetail,
        name: AppRouteNames.activityDetail,
        builder: (context, state) {
          // Activity ID is passed in path, but DetailScreen uses selectedActivityProvider
          // The provider should be set before navigating (via goToActivityDetail extension)
          return const DetailScreen();
        },
      ),
      // Segment Detail - outside shell for full-screen experience
      // Segment name is passed as query parameter: /segment/123?name=SegmentName
      GoRoute(
        path: AppRoutePaths.segmentDetail,
        name: AppRouteNames.segmentDetail,
        builder: (context, state) {
          final segmentIdStr = state.pathParameters['segmentId'];
          final segmentId = int.tryParse(segmentIdStr ?? '') ?? 0;
          final segmentName = state.uri.queryParameters['name'] ?? 'Segment';
          return SegmentDetailScreen(
            segmentId: segmentId,
            segmentName: segmentName,
          );
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page Not Found')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found: ${state.uri.path}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(AppRoutePaths.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

/// Extension methods for easier navigation
extension GoRouterNavigation on BuildContext {
  /// Navigate to activity detail screen
  /// Note: The caller should set selectedActivityProvider before calling this
  void goToActivityDetail(int activityId) {
    goNamed(
      AppRouteNames.activityDetail,
      pathParameters: {'activityId': activityId.toString()},
    );
  }

  /// Navigate to segment detail screen
  void goToSegmentDetail(int segmentId, String segmentName) {
    goNamed(
      AppRouteNames.segmentDetail,
      pathParameters: {'segmentId': segmentId.toString()},
      queryParameters: {'name': segmentName},
    );
  }

  /// Navigate to a main section by index
  void goToSection(int index) {
    go(NavIndex.toPath(index));
  }
}
