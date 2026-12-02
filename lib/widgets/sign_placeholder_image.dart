// The styled box shown wherever a real sign photo will go later.
// It shows a faded hand icon, the label of the sign and a tiny caption,
// so the pages already look finished before we add our own images.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A light teal box standing in for a missing sign image.
class SignPlaceholderImage extends StatelessWidget {
  const SignPlaceholderImage({
    super.key,
    required this.label,
    this.isCompact = false,
    this.showLabel = true,
  });

  /// The label of the sign, for example 'A' or 'Hello'.
  final String label;

  /// True inside the small grid cards, where there is less room.
  final bool isCompact;

  /// False in a quiz question, where showing the label would give the
  /// answer away. A question mark is shown instead.
  final bool showLabel;

  /// Picks the icon size for the small and the large version.
  double _iconSize() {
    if (isCompact) {
      return 20;
    }
    return 56;
  }

  /// Picks the label size for the small and the large version.
  double _labelSize() {
    if (isCompact) {
      return 16;
    }
    return 34;
  }

  /// Returns the text drawn in the box: the label of the sign, or a
  /// question mark when the label has to stay hidden.
  String _boxText() {
    if (showLabel) {
      return label;
    }
    return '?';
  }

  /// Picks the padding, which is tighter inside the small grid cards.
  EdgeInsets _boxPadding() {
    if (isCompact) {
      return const EdgeInsets.all(6);
    }
    return const EdgeInsets.all(16);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: _boxPadding(),
      // The outer FittedBox shrinks the icon and the label together when
      // the phone is set to a very large text size. Without it the label
      // would grow taller than the picture area and be cut off.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.back_hand_outlined,
              size: _iconSize(),
              color: AppColors.primary.withValues(alpha: 0.35),
            ),
            const SizedBox(height: 4),
            // FittedBox shrinks a long label such as "Good morning" until it
            // fits the box, instead of cutting it off with three dots.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _boxText(),
                maxLines: 1,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.primaryDark,
                  fontSize: _labelSize(),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // The caption is hidden in the small grid cards, where a third
            // line of text would not fit.
            if (!isCompact)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'Image coming soon',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
