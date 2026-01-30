import 'package:flutter/material.dart';

/// Utility class for determining climb difficulty colors based on gradient percentage
///
/// Provides a single source of truth for grade-based color mapping used throughout
/// the app for visualizing climb difficulty.
class ClimbColors {
  /// Returns a color representing the difficulty of a climb based on its grade percentage
  ///
  /// Color scale ranges from dark blue (nearly flat) through green, yellow, orange
  /// to dark red (extreme difficulty).
  ///
  /// - < 1%: Dark blue (nearly flat)
  /// - 1-2%: Blue (very easy)
  /// - 2-3%: Light blue (very easy)
  /// - 3-4%: Green (easy)
  /// - 4-5%: Light green/yellow (easy-moderate)
  /// - 5-7%: Yellow/orange (moderate)
  /// - 7-10%: Orange (moderate-hard to hard)
  /// - 10-13%: Red-orange to red (steep to very steep)
  /// - 13-20%: Dark red (very steep to extreme)
  /// - 20%+: Darkest red (extreme to insane)
  static Color getGradeColor(double grade) {
    // Ultra-detailed color gradations - more colors for finer gradient differences
    if (grade >= 25) return const Color(0xFF8B0000); // Darkest red - insane
    if (grade >= 20) return const Color(0xFFB71C1C); // Very dark red - extreme
    if (grade >= 18) return const Color(0xFFC62828); // Dark red+ - very extreme
    if (grade >= 15) return const Color(0xFFD32F2F); // Dark red - very steep
    if (grade >= 13) return const Color(0xFFE53935); // Red - very steep
    if (grade >= 12) return const Color(0xFFE64A19); // Red-orange - steep
    if (grade >= 11) return const Color(0xFFEF5350); // Light red - steep
    if (grade >= 10) return const Color(0xFFFF6F00); // Dark orange - steep
    if (grade >= 9) return const Color(0xFFFF7043); // Orange-red - hard
    if (grade >= 8) return const Color(0xFFFF8F00); // Orange - hard
    if (grade >= 7.5) return const Color(0xFFFF9800); // Orange - moderate-hard
    if (grade >= 7) {
      return const Color(0xFFFFA726); // Light orange - moderate-hard
    }
    if (grade >= 6.5) {
      return const Color(0xFFFFB74D); // Light orange+ - moderate
    }
    if (grade >= 6) return const Color(0xFFFFB300); // Yellow-orange - moderate
    if (grade >= 5.5) {
      return const Color(0xFFFFCA28); // Yellow-orange - moderate
    }
    if (grade >= 5) return const Color(0xFFFDD835); // Yellow - moderate
    if (grade >= 4.5) {
      return const Color(0xFFFFEE58); // Light yellow - easy-moderate
    }
    if (grade >= 4) {
      return const Color(0xFF9CCC65); // Light green - easy-moderate
    }
    if (grade >= 3.5) return const Color(0xFF8BC34A); // Light green+ - easy
    if (grade >= 3) return const Color(0xFF66BB6A); // Green - easy
    if (grade >= 2.5) return const Color(0xFF4CAF50); // Green+ - easy
    if (grade >= 2) return const Color(0xFF42A5F5); // Light blue - very easy
    if (grade >= 1.5) return const Color(0xFF2196F3); // Blue - very easy
    if (grade >= 1) return const Color(0xFF1E88E5); // Blue+ - flat
    return const Color(0xFF1976D2); // Dark blue - nearly flat
  }

  /// Returns a human-readable difficulty label for a given grade
  static String getDifficultyLabel(double grade) {
    if (grade >= 25) return 'Insane';
    if (grade >= 20) return 'Extreme';
    if (grade >= 15) return 'Very Steep';
    if (grade >= 10) return 'Steep';
    if (grade >= 7) return 'Moderate-Hard';
    if (grade >= 5) return 'Moderate';
    if (grade >= 3) return 'Easy';
    if (grade >= 1) return 'Very Easy';
    return 'Nearly Flat';
  }
}
