// The two rows of buttons at the bottom of the call screen. The first row
// controls the microphone, the camera and ending the call; the second row
// switches the sign recognition card and the caption card on and off.
// The call screen passes the current values and one callback per button.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/outlined_action_button.dart';

/// The control rows of the call screen.
class CallControls extends StatelessWidget {
  const CallControls({
    super.key,
    required this.isMicrophoneOn,
    required this.isCameraOn,
    required this.areSignsOn,
    required this.areCaptionsOn,
    required this.onMicrophoneTapped,
    required this.onCameraTapped,
    required this.onFlipTapped,
    required this.onEndCallTapped,
    required this.onSignsTapped,
    required this.onCaptionsTapped,
  });

  /// True while the microphone is on.
  final bool isMicrophoneOn;

  /// True while the camera is on.
  final bool isCameraOn;

  /// True while the sign recognition card is shown.
  final bool areSignsOn;

  /// True while the caption card is shown.
  final bool areCaptionsOn;

  /// Switches the microphone.
  final VoidCallback onMicrophoneTapped;

  /// Switches the camera.
  final VoidCallback onCameraTapped;

  /// Asks to swap the front and back camera.
  final VoidCallback onFlipTapped;

  /// Ends the call.
  final VoidCallback onEndCallTapped;

  /// Switches the sign recognition card.
  final VoidCallback onSignsTapped;

  /// Switches the caption card.
  final VoidCallback onCaptionsTapped;

  /// Returns the text of a button that is either on or off.
  String _onOffLabel(String name, bool isOn) {
    if (isOn) {
      return '$name On';
    }
    return '$name Off';
  }

  /// Builds the red End call button.
  Widget _buildEndCallButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onEndCallTapped,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.danger,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        icon: const Icon(Icons.call_end),
        label: const Text('End call'),
      ),
    );
  }

  /// Builds the microphone, camera and flip row.
  Widget _buildDeviceRow() {
    return Row(
      children: [
        Expanded(
          child: OutlinedActionButton(
            label: _onOffLabel('Mic', isMicrophoneOn),
            icon: Icons.mic_none_outlined,
            onPressed: onMicrophoneTapped,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedActionButton(
            label: _onOffLabel('Video', isCameraOn),
            icon: Icons.videocam_outlined,
            onPressed: onCameraTapped,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedActionButton(
            label: 'Flip',
            icon: Icons.flip_camera_android_outlined,
            onPressed: onFlipTapped,
          ),
        ),
      ],
    );
  }

  /// Builds the signs and captions row.
  Widget _buildFeatureRow() {
    return Row(
      children: [
        Expanded(
          child: OutlinedActionButton(
            label: _onOffLabel('Signs:', areSignsOn),
            onPressed: onSignsTapped,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedActionButton(
            label: _onOffLabel('Captions:', areCaptionsOn),
            onPressed: onCaptionsTapped,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildDeviceRow(),
        const SizedBox(height: 10),
        _buildFeatureRow(),
        const SizedBox(height: 10),
        _buildEndCallButton(),
      ],
    );
  }
}
