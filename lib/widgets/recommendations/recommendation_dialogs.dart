import 'package:flutter/material.dart';
import 'package:zwiftdataviewer/utils/theme.dart';

/// Utility class for showing recommendation-related dialogs
///
/// Provides standardized dialogs for regenerating recommendations
/// and viewing recommendation settings.
class RecommendationDialogs {
  /// Shows a dialog for regenerating recommendations with AI or algorithmic options
  static void showRegenerateDialog({
    required BuildContext context,
    required VoidCallback onGenerateAI,
    required VoidCallback onGenerateFromRoutes,
  }) {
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
              '• AI Recommendations: Uses Google Gemini AI to analyze your performance',
              style: TextStyle(fontSize: 13),
            ),
            SizedBox(height: 8.0),
            Text(
              '• From Route Data: Uses algorithmic analysis without AI',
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
              onGenerateFromRoutes();
            },
            child: const Text('From Route Data'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onGenerateAI();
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

  /// Shows a dialog explaining recommendation settings and how they work
  static void showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Recommendation Settings'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('AI-powered route recommendations analyze your:'),
            SizedBox(height: 8.0),
            Text('• Recent route completions'),
            Text('• Performance metrics'),
            Text('• Preferred difficulty levels'),
            Text('• World exploration patterns'),
            SizedBox(height: 16.0),
            Text(
              'Recommendations are updated based on your latest activities.',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
          ],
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
}
