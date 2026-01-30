import 'package:flutter/material.dart';

/// A standardized card widget for settings screens
///
/// Provides a consistent layout for settings items with a label on the left
/// and a control widget (Switch, TextField, Button, etc.) on the right.
class SettingsCard extends StatelessWidget {
  final String label;
  final Widget control;
  final double elevation;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const SettingsCard({
    super.key,
    required this.label,
    required this.control,
    this.elevation = 2.0,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: elevation,
      margin: margin,
      child: Padding(
        padding: padding ??
            const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            control,
          ],
        ),
      ),
    );
  }
}
