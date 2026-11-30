// The white rounded card used by every section of the app.
// All of our cards share the same radius, border and padding, so they are
// written once here instead of being copied into each screen.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A white card with a thin border and rounded corners.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  /// The content of the card.
  final Widget child;

  /// The space between the border and the content.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: padding,
      child: child,
    );
  }
}
