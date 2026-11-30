// The main filled button of the app, used for actions like
// "Save profile" and "Back to dictionary".
// Only one of these should be the main action on a screen.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A filled teal button with white text and an optional icon.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// The text shown inside the button.
  final String label;

  /// What happens when the button is tapped.
  final VoidCallback onPressed;

  /// An optional icon shown before the text.
  final IconData? icon;

  /// The shared style of this button, so both versions look the same.
  ButtonStyle _buildStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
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
      return ElevatedButton.icon(
        onPressed: onPressed,
        style: _buildStyle(),
        // The icon is only read here, after the null check above.
        icon: Icon(icon!, size: 18),
        label: _buildLabelText(),
      );
    }
    return ElevatedButton(
      onPressed: onPressed,
      style: _buildStyle(),
      child: _buildLabelText(),
    );
  }
}
