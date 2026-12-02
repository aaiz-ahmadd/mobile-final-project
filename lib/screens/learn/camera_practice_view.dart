// The Camera Practice tab of the Learn page. It shows one target letter,
// its placeholder picture and the dashed area where the camera preview will
// go. The letter stepper already works, so our team can walk through A to Z
// now; the real hand checking arrives with the sign model.

import 'package:flutter/material.dart';

import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/dashed_box.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/sign_placeholder_image.dart';
import 'package:final_project/widgets/status_badge.dart';

/// The practice view, used both as a Learn tab and as a pushed screen.
class CameraPracticeView extends StatefulWidget {
  const CameraPracticeView({super.key, required this.initialLetter});

  /// The letter to start on, for example 'K'.
  final String initialLetter;

  @override
  State<CameraPracticeView> createState() => _CameraPracticeViewState();
}

/// Holds which letter of the alphabet is the practice target.
class _CameraPracticeViewState extends State<CameraPracticeView> {
  /// The 26 letter signs, in A to Z order.
  final List<Sign> _letters = alphabetSigns();

  /// Which letter is the target, counting from 0.
  int _letterIndex = 0;

  @override
  void initState() {
    super.initState();
    _letterIndex = _indexOfLetter(widget.initialLetter);
  }

  /// Returns the position of a letter in the list, or 0 when it is unknown.
  int _indexOfLetter(String letter) {
    String wantedId = letter.toLowerCase();
    for (int index = 0; index < _letters.length; index++) {
      if (_letters[index].id == wantedId) {
        return index;
      }
    }
    return 0;
  }

  /// Goes back one letter.
  void _showPreviousLetter() {
    setState(() {
      _letterIndex = _letterIndex - 1;
    });
  }

  /// Goes forward one letter.
  void _showNextLetter() {
    setState(() {
      _letterIndex = _letterIndex + 1;
    });
  }

  /// Skips this letter. After Z it starts again at A, so practising never
  /// runs into a dead end.
  void _skipLetter() {
    int nextIndex = _letterIndex + 1;
    if (nextIndex >= _letters.length) {
      nextIndex = 0;
    }
    setState(() {
      _letterIndex = nextIndex;
    });
  }

  /// Returns the Previous action, or null on the letter A.
  VoidCallback? _previousLetterAction() {
    if (_letterIndex <= 0) {
      return null;
    }
    return _showPreviousLetter;
  }

  /// Returns the Next action, or null on the letter Z.
  VoidCallback? _nextLetterAction() {
    if (_letterIndex >= _letters.length - 1) {
      return null;
    }
    return _showNextLetter;
  }

  /// Builds the card with the target letter and its picture.
  Widget _buildTargetCard() {
    Sign letterSign = _letters[_letterIndex];
    return AppCard(
      child: Column(
        children: [
          const SectionLabel(text: 'Practise this letter'),
          const SizedBox(height: 6),
          Text(
            letterSign.label,
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontSize: 64,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 180,
            child: Center(child: SignPlaceholderImage(label: letterSign.label)),
          ),
          const SizedBox(height: 8),
          Text(
            'Letter ${_letterIndex + 1} of ${_letters.length}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  /// Builds the dashed area where the camera preview will appear later.
  Widget _buildCameraArea() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionLabel(text: 'Your camera')),
              const StatusBadge(text: 'Camera off', color: AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 10),
          DashedBox(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 36),
            child: Column(
              children: [
                const Icon(
                  Icons.videocam_off_outlined,
                  size: 48,
                  color: AppColors.textMuted,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Camera practice coming soon',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'The camera will tell you whether your hand matches the letter.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  /// Builds the three letter buttons.
  Widget _buildLetterButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedActionButton(
                label: 'Previous letter',
                onPressed: _previousLetterAction(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedActionButton(
                label: 'Next letter',
                onPressed: _nextLetterAction(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedActionButton(
            label: 'Skip',
            icon: Icons.skip_next_outlined,
            onPressed: _skipLetter,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTargetCard(),
          const SizedBox(height: 12),
          _buildCameraArea(),
          const SizedBox(height: 12),
          _buildLetterButtons(),
        ],
      ),
    );
  }
}
