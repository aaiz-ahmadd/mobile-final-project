// The four big cards of the Translate page: the camera placeholder, the
// demo letter strip, the live prediction and the reply from the other
// person. They live here so live_translator_screen.dart stays short. Each
// card only draws what the page hands it and reports taps with a callback.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/dashed_box.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/status_badge.dart';
import 'package:final_project/widgets/tag_pill.dart';

/// The camera area with its status pill, Start or Pause, and Flip camera.
class TranslateCameraCard extends StatelessWidget {
  const TranslateCameraCard({
    super.key,
    required this.isListening,
    required this.onStartTapped,
    required this.onFlipTapped,
  });

  /// True after Start is pressed.
  final bool isListening;

  /// Switches between Start and Pause.
  final VoidCallback onStartTapped;

  /// Asks to swap the front and back camera.
  final VoidCallback onFlipTapped;

  /// Returns the status pill of the camera area.
  Widget _buildStatusBadge() {
    if (isListening) {
      return const StatusBadge(text: 'Ready', color: AppColors.success);
    }
    return const StatusBadge(text: 'Paused', color: AppColors.textMuted);
  }

  /// Returns the text of the Start and Pause button.
  String _startButtonLabel() {
    if (isListening) {
      return 'Pause';
    }
    return 'Start';
  }

  /// Returns the icon of the Start and Pause button.
  IconData _startButtonIcon() {
    if (isListening) {
      return Icons.pause;
    }
    return Icons.play_arrow;
  }

  /// Builds the dashed box where the camera preview will appear later.
  Widget _buildCameraFrame() {
    return DashedBox(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      child: Column(
        children: [
          const Icon(
            Icons.videocam_off_outlined,
            size: 48,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 10),
          const Text(
            'Camera preview coming soon',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Keep your hand inside this frame when the camera works.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionLabel(text: 'Camera')),
              _buildStatusBadge(),
            ],
          ),
          const SizedBox(height: 10),
          _buildCameraFrame(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedActionButton(
                  label: _startButtonLabel(),
                  icon: _startButtonIcon(),
                  onPressed: onStartTapped,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedActionButton(
                  label: 'Flip camera',
                  icon: Icons.flip_camera_android_outlined,
                  onPressed: onFlipTapped,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The strip of small buttons that stands in for the camera until the sign
/// model is added. It carries a Demo tag, because it is not a real
/// recognition.
class DemoInputCard extends StatelessWidget {
  const DemoInputCard({
    super.key,
    required this.keys,
    required this.onKeyTapped,
  });

  /// The keys of the strip: A to Z, then Space and Del.
  final List<String> keys;

  /// Called with the key the user tapped.
  final void Function(String key) onKeyTapped;

  /// Returns how wide one key is. Space and Del need more room than a
  /// single letter.
  double _keyWidth(String key) {
    if (key.length > 1) {
      return 78;
    }
    return 52;
  }

  /// Builds one key of the strip. The strip scrolls sideways, so every key
  /// keeps a small gap on its right.
  Widget _buildKey(String key) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: SizedBox(
        width: _keyWidth(key),
        child: OutlinedActionButton(
          label: key,
          onPressed: () => onKeyTapped(key),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionLabel(text: 'Demo input')),
              const TagPill(text: 'Demo'),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Demo input: replaces the camera until the sign model is added.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: keys.length,
              itemBuilder: (BuildContext listContext, int index) {
                return _buildKey(keys[index]);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The card with the letter the demo strip last set, the Accept button and
/// the look-alike alternative.
class PredictionCard extends StatelessWidget {
  const PredictionCard({
    super.key,
    required this.predictedLetter,
    required this.alternativeLetter,
    required this.onAcceptTapped,
    required this.onAlternativeTapped,
  });

  /// The letter on the pill, or '' when there is none.
  final String predictedLetter;

  /// Another letter from the same look-alike group, or ''.
  final String alternativeLetter;

  /// Accepts the predicted letter, or null while there is none.
  final VoidCallback? onAcceptTapped;

  /// Accepts the alternative letter instead.
  final VoidCallback onAlternativeTapped;

  /// Builds the big pill that shows the predicted letter.
  Widget _buildPill() {
    String letter = predictedLetter;
    if (letter.isEmpty) {
      letter = '—';
    }
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(999),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
      child: Text(
        letter,
        style: const TextStyle(
          color: AppColors.primaryDark,
          fontSize: 40,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Live prediction'),
          const SizedBox(height: 10),
          Center(child: _buildPill()),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: 'Accept letter',
              icon: Icons.check,
              onPressed: onAcceptTapped,
            ),
          ),
          // The alternative only exists for letters that have look-alikes.
          if (alternativeLetter.isNotEmpty) const SizedBox(height: 12),
          if (alternativeLetter.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: OutlinedActionButton(
                label: 'Alternative: $alternativeLetter',
                onPressed: onAlternativeTapped,
              ),
            ),
        ],
      ),
    );
  }
}

/// The card where the hearing person types a reply, with the highlighted
/// preview and its Show in ASL button.
class ReplyCard extends StatelessWidget {
  const ReplyCard({
    super.key,
    required this.replyController,
    required this.replyText,
    required this.onReplyChanged,
    required this.onMicrophoneTapped,
    required this.onShowInAslTapped,
  });

  /// Holds what the other person types.
  final TextEditingController replyController;

  /// The reply as it is now.
  final String replyText;

  /// Called on every key press in the reply field.
  final void Function(String text) onReplyChanged;

  /// Asks for speech to text, which is not ready yet.
  final VoidCallback onMicrophoneTapped;

  /// Opens the fingerspelling slideshow of the reply.
  final VoidCallback onShowInAslTapped;

  /// Builds the highlighted card with the reply and its ASL button.
  Widget _buildReplyPreview() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            replyText,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: 'Show in ASL',
              icon: Icons.sign_language,
              onPressed: onShowInAslTapped,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool hasReply = replyText.trim().isNotEmpty;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: "Other person's reply"),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: replyController,
                  onChanged: onReplyChanged,
                  decoration: const InputDecoration(hintText: 'Type a reply…'),
                ),
              ),
              IconButton(
                onPressed: onMicrophoneTapped,
                icon: const Icon(Icons.mic_none_outlined),
                tooltip: 'Speak the reply',
              ),
            ],
          ),
          if (hasReply) const SizedBox(height: 12),
          if (hasReply) _buildReplyPreview(),
        ],
      ),
    );
  }
}
