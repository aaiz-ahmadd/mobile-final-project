// One card in the dictionary grid: a placeholder sign image with the label
// under it. The card turns dark teal when it is the sign the user opened
// last, which is how the mockup highlights the selected sign.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/sign_placeholder_image.dart';

/// A tappable grid card showing one sign.
class SignCard extends StatelessWidget {
  const SignCard({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  /// The label of the sign, for example 'A' or 'Hello'.
  final String label;

  /// True when this is the last sign the user opened.
  final bool isSelected;

  /// What happens when the card is tapped.
  final VoidCallback onTap;

  /// Picks the background and border of the card.
  BoxDecoration _buildDecoration() {
    if (isSelected) {
      return BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryDark),
      );
    }
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    );
  }

  /// Picks the color of the label under the image.
  Color _labelColor() {
    if (isSelected) {
      return Colors.white;
    }
    return AppColors.textPrimary;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: _buildDecoration(),
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SignPlaceholderImage(label: label, isCompact: true),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _labelColor(),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
