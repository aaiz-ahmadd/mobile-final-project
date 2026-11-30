// A small bold title placed above a section of a page.
// Using one widget keeps every section title the same size and spacing.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// A small bold section title, for example "How to sign".
class SectionLabel extends StatelessWidget {
  const SectionLabel({super.key, required this.text});

  /// The title text.
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
