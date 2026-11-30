// A white button with a thin border, used for the secondary actions
// such as "Find by camera", "Compare" and "Reset to defaults".
// It keeps every secondary button in the app the same size and shape.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A white outlined button with dark text and an optional icon.
class OutlinedActionButton extends StatelessWidget {
  const OutlinedActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// The text shown inside the button.
  final String label;

  /// What happens when the button is tapped. Pass null to grey the button
  /// out, which the frame buttons do at the first and the last frame.
  final VoidCallback? onPressed;

  /// An optional icon shown before the text.
  final IconData? icon;

  /// The shared style of this button, so both versions look the same.
  ButtonStyle _buildStyle() {
    return OutlinedButton.styleFrom(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      side: const BorderSide(color: AppColors.border),
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    );
  }

  /// Builds the text, which is shortened when the button is narrow.
  Widget _buildLabelText() {
    return Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
  }

  @override
  Widget build(BuildContext context) {
    // Flutter has two different constructors, one with an icon and one without.
    if (icon != null) {
      return OutlinedButton.icon(
        onPressed: onPressed,
        style: _buildStyle(),
        // The icon is only read here, after the null check above.
        icon: Icon(icon!, size: 18),
        label: _buildLabelText(),
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: _buildStyle(),
      child: _buildLabelText(),
    );
  }
}
