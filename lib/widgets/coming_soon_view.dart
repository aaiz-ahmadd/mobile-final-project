// The small placeholder body used by the five tabs that are not built yet.
// It shows one icon, the words "Coming soon" and a single line that says
// what the finished page will do.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A centered "Coming soon" message for a page that is not built yet.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({
    super.key,
    required this.icon,
    required this.description,
  });

  /// The icon of the tab this page belongs to.
  final IconData icon;

  /// One short line describing the finished page.
  final String description;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text(
              'Coming soon',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
