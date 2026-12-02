// The pushed version of the Camera Practice view. The Lessons page and the
// Dictionary detail page open it for one letter, so the user can practise a
// sign without first finding the Learn tab.

import 'package:flutter/material.dart';

import 'package:final_project/screens/learn/camera_practice_view.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/asl_header.dart';

/// The Camera Practice page for one letter.
class CameraPracticeScreen extends StatelessWidget {
  const CameraPracticeScreen({super.key, required this.letter});

  /// The letter to start on, for example 'K'.
  final String letter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AslHeader(
            title: 'Camera Practice',
            pageKey: 'learn',
            showBackButton: true,
          ),
          Expanded(child: CameraPracticeView(initialLetter: letter)),
        ],
      ),
    );
  }
}
