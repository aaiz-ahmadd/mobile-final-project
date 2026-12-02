// The picture part of the call screen: the big remote video box with the
// small self preview in its corner for a video call, or one large avatar
// for a voice call. Real video needs WebRTC, which is a later version, so
// both boxes are dashed placeholders that say what will appear there.

import 'package:flutter/material.dart';

import 'package:final_project/models/contact.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/dashed_box.dart';

/// The video or avatar area of the call screen.
class CallVideoArea extends StatelessWidget {
  const CallVideoArea({
    super.key,
    required this.contact,
    required this.isVideo,
    required this.isCameraOn,
  });

  /// The person on the other side of the call.
  final Contact contact;

  /// True for a video call, false for a voice call.
  final bool isVideo;

  /// False once the user switches their own camera off.
  final bool isCameraOn;

  /// Returns the line shown inside the small self preview.
  String _selfPreviewText() {
    if (isCameraOn) {
      return 'My camera';
    }
    return 'Camera off';
  }

  /// Builds the large remote video placeholder.
  Widget _buildRemoteBox() {
    return DashedBox(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 44),
      child: Column(
        children: [
          const Icon(
            Icons.videocam_outlined,
            size: 48,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 10),
          const Text(
            'Remote video placeholder',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Face and hands stay visible in the real call.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  /// Builds the small self preview box in the corner.
  Widget _buildSelfPreview() {
    return Container(
      width: 110,
      height: 72,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: Text(
          _selfPreviewText(),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.primaryDark,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  /// Builds the large avatar shown during a voice call.
  Widget _buildVoiceAvatar() {
    return Column(
      children: [
        CircleAvatar(
          radius: 56,
          backgroundColor: AppColors.primaryLight,
          child: Text(
            contact.initials(),
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 40,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          contact.name,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Voice call',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isVideo) {
      return _buildVoiceAvatar();
    }
    // Stack puts the small self preview on top of the remote video, the
    // way a video call app does.
    return Stack(
      children: [
        _buildRemoteBox(),
        Positioned(right: 10, bottom: 10, child: _buildSelfPreview()),
      ],
    );
  }
}
