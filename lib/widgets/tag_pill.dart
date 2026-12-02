// The small rounded tag that labels a sign, for example "Alphabet" or
// "One-handed". The detail page and the compare page both show these,
// so the shape and the colors are written once here.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A small light teal pill with short text inside.
class TagPill extends StatelessWidget {
  const TagPill({super.key, required this.text});

  /// The short text of the tag.
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(999),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      // A pill usually shares a row with a title or a caption, so its
      // text stays on one line and may only grow to 1.2 times the normal
      // size even when the phone asks for much larger text.
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.primaryDark,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
