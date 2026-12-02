// One quick phrase button of the SOS page grid.
// Every category has its own color, so the user can find a medical or a
// police phrase by its color alone. A long press is used by the Saved
// category to delete a phrase.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A tappable card with one quick phrase inside.
class PhraseButton extends StatelessWidget {
  const PhraseButton({
    super.key,
    required this.text,
    required this.color,
    required this.onTap,
    this.onLongPress,
  });

  /// The phrase shown on the button.
  final String text;

  /// The color of the category this phrase belongs to.
  final Color color;

  /// What happens when the button is tapped.
  final VoidCallback onTap;

  /// What happens on a long press, or null when a long press does nothing.
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Material(
      // A very light wash of the category color keeps the phrase readable
      // in dark text while still showing which category it comes from.
      color: color.withValues(alpha: 0.10),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: color),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
