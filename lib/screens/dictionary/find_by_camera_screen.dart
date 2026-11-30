// The placeholder page behind the "Find by camera" button.
// The camera and the sign model belong to a later version of the app, so
// this page only explains what the finished feature will do.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/dashed_box.dart';
import 'package:final_project/widgets/primary_button.dart';

/// The "Find by Camera" placeholder page.
class FindByCameraScreen extends StatelessWidget {
  const FindByCameraScreen({super.key});

  /// Builds the dashed camera frame with its one line of text.
  Widget _buildCameraFrame() {
    return DashedBox(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Column(
        children: [
          const Icon(
            Icons.videocam_off_outlined,
            size: 52,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 12),
          const Text(
            'Camera recognition coming soon',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the scrolling body under the page header.
  Widget _buildBody(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCameraFrame(),
          const SizedBox(height: 12),
          const Text(
            'Will identify fingerspelled letters A–Z.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: PrimaryButton(
              label: 'Back to dictionary',
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AslHeader(
            title: 'Find by Camera',
            pageKey: 'dictionary',
            showBackButton: true,
          ),
          Expanded(child: _buildBody(context)),
        ],
      ),
    );
  }
}
