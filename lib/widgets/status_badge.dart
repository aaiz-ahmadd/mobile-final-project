// The small colored pill that shows the state of a camera or a microphone,
// for example "Camera off", "Paused" or "Ready". The Learn practice tab and
// the Translate page both use it, so the shape and the dot live here.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A small pill with a colored dot and a short status text.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.text, required this.color});

  /// The status text, for example 'Ready'.
  final String text;

  /// The color of the dot and the text.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          // The badge shares a row with a title, so its text stays on one
          // line and may only grow to 1.2 times the normal size.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.2,
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
