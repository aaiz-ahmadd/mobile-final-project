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
    return SizedBox(
      width: double.infinity,
      // Material, and not a plain Container, because list tiles and
      // switches draw their tap ripple on the nearest Material above them.
      child: Material(
        color: AppColors.surface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
