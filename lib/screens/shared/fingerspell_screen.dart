// The "Show in ASL" page. It spells a message out letter by letter with the
// placeholder sign pictures, one letter per second, so a hearing person can
// see what the message looks like in fingerspelling. The SOS page and the
// Translate page both open it. The timer is cancelled in dispose().

// Timer comes from dart:async and moves to the next letter every second.
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/sign_placeholder_image.dart';

/// The step text used for the short pause between two words.
const String pauseStep = ' ';

/// Spells one message out as a slideshow of letter signs.
class FingerspellScreen extends StatefulWidget {
  const FingerspellScreen({
    super.key,
    required this.text,
    required this.pageKey,
  });

  /// The message to spell out.
  final String text;

  /// Which Quick help tips the header shows, for example 'sos'.
  final String pageKey;

  @override
  State<FingerspellScreen> createState() => _FingerspellScreenState();
}

/// Holds the letters to spell, the step on screen and the timer.
class _FingerspellScreenState extends State<FingerspellScreen> {
  /// One entry per letter of the message, plus a pause between words.
  List<String> _steps = [];

  /// Which step is on screen, counting from 0.
  int _stepIndex = 0;

  /// The timer that moves to the next letter once a second.
  Timer? _playTimer;

  @override
  void initState() {
    super.initState();
    _steps = buildFingerspellSteps(widget.text);
    if (_steps.isNotEmpty) {
      _startPlaying();
    }
  }

  @override
  void dispose() {
    _stopPlaying();
    super.dispose();
  }

  /// Stops the slideshow timer if one is running.
  void _stopPlaying() {
    if (_playTimer != null) {
      // The timer exists here, so it is safe to use it.
      _playTimer!.cancel();
      _playTimer = null;
    }
  }

  /// Starts again at the first letter and plays one letter per second.
  void _startPlaying() {
    _stopPlaying();
    setState(() {
      _stepIndex = 0;
    });
    _playTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (_stepIndex >= _steps.length - 1) {
        // The last letter is on screen, so the slideshow is finished.
        _stopPlaying();
        return;
      }
      setState(() {
        _stepIndex = _stepIndex + 1;
      });
    });
  }

  /// Goes back one letter and stops the slideshow.
  void _showPreviousStep() {
    _stopPlaying();
    setState(() {
      _stepIndex = _stepIndex - 1;
    });
  }

  /// Goes forward one letter and stops the slideshow.
  void _showNextStep() {
    _stopPlaying();
    setState(() {
      _stepIndex = _stepIndex + 1;
    });
  }

  /// Returns the Previous action, or null at the first letter so the
  /// button greys out instead of doing nothing.
  VoidCallback? _previousStepAction() {
    if (_stepIndex <= 0) {
      return null;
    }
    return _showPreviousStep;
  }

  /// Returns the Next action, or null at the last letter.
  VoidCallback? _nextStepAction() {
    if (_stepIndex >= _steps.length - 1) {
      return null;
    }
    return _showNextStep;
  }

  /// Builds the picture of one letter. The label comes from allSigns, so
  /// this page shows the same letter name as the dictionary.
  Widget _buildLetterCard(String letter) {
    Sign? letterSign = findSignById(letter.toLowerCase());
    String label = letter;
    if (letterSign != null) {
      // The letter is in the dictionary, so its own label is used.
      label = letterSign.label;
    }
    return SizedBox(
      height: 220,
      child: Center(child: SignPlaceholderImage(label: label)),
    );
  }

  /// Builds the short pause shown between two words.
  Widget _buildPauseCard() {
    return SizedBox(
      height: 220,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.space_bar, size: 56, color: AppColors.textMuted),
            const SizedBox(height: 8),
            const Text(
              'Space',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Short pause between words',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the picture area of the step that is on screen.
  Widget _buildPictureArea() {
    String step = _steps[_stepIndex];
    if (step == pauseStep) {
      return _buildPauseCard();
    }
    return _buildLetterCard(step);
  }

  /// Builds the card with the picture and the progress line.
  Widget _buildPlayerCard() {
    return AppCard(
      child: Column(
        children: [
          _buildPictureArea(),
          const SizedBox(height: 10),
          Text(
            '${_stepIndex + 1} of ${_steps.length}',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  /// Builds the card that shows the whole message being spelled.
  Widget _buildMessageCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Message',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            widget.text,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  /// Builds the Previous and Next buttons.
  Widget _buildStepButtonsRow() {
    return Row(
      children: [
        Expanded(
          child: OutlinedActionButton(
            label: 'Previous',
            onPressed: _previousStepAction(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedActionButton(
            label: 'Next',
            onPressed: _nextStepAction(),
          ),
        ),
      ],
    );
  }

  /// Builds the Replay button and the two step buttons under it.
  Widget _buildControls() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedActionButton(
            label: 'Replay',
            icon: Icons.replay,
            onPressed: _startPlaying,
          ),
        ),
        const SizedBox(height: 12),
        _buildStepButtonsRow(),
      ],
    );
  }

  /// Builds the message shown when there is no letter to spell.
  Widget _buildEmptyState() {
    return AppCard(
      child: Column(
        children: [
          const Icon(Icons.text_fields, size: 44, color: AppColors.textMuted),
          const SizedBox(height: 10),
          const Text(
            'No letters to spell. Write a message with letters A to Z.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  /// Builds the scrolling body under the page header.
  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMessageCard(),
          const SizedBox(height: 12),
          if (_steps.isEmpty) _buildEmptyState(),
          if (_steps.isNotEmpty) _buildPlayerCard(),
          if (_steps.isNotEmpty) const SizedBox(height: 12),
          if (_steps.isNotEmpty) _buildControls(),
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
          AslHeader(
            title: 'Show in ASL',
            pageKey: widget.pageKey,
            showBackButton: true,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}

/// Turns a message into the steps of the slideshow: one step per letter
/// A to Z, and one short pause step between two words. Digits, punctuation
/// and extra spaces are left out, because we only have letter pictures.
List<String> buildFingerspellSteps(String text) {
  List<String> steps = [];
  String upperText = text.toUpperCase();
  for (int index = 0; index < upperText.length; index++) {
    String character = upperText[index];
    if (_isLetterAtoZ(character)) {
      steps.add(character);
    } else if (_shouldAddPause(steps)) {
      steps.add(pauseStep);
    }
  }
  // A message can end with a space or a full stop, and a pause at the very
  // end would only waste a second of the slideshow.
  if (steps.isNotEmpty && steps[steps.length - 1] == pauseStep) {
    steps.removeLast();
  }
  return steps;
}

/// Tells whether this single character is a letter from A to Z.
bool _isLetterAtoZ(String character) {
  return 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.contains(character);
}

/// Tells whether a pause step may be added now. A pause only makes sense
/// after a letter, and two pauses in a row are not needed.
bool _shouldAddPause(List<String> steps) {
  if (steps.isEmpty) {
    return false;
  }
  return steps[steps.length - 1] != pauseStep;
}
