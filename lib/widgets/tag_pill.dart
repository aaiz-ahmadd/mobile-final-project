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
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
