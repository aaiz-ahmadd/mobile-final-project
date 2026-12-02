// The full screen white page that shows one message as large as possible,
// so a hearing person can read it from across a counter or a car window.
// It has a Flip 180° button for the person facing the user, and tapping the
// message closes the page. The SOS page and the Translate page both use it.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/outlined_action_button.dart';

/// Returns the font size for a message of this many characters.
/// Short messages get very large text and long messages get smaller text,
/// so the whole message still fits. The message canvas on the SOS page uses
/// the same helper, so a message looks the same in both places.
double fontSizeForLength(int characterCount) {
  if (characterCount <= 8) {
    return 72;
  }
  if (characterCount <= 16) {
    return 56;
  }
  if (characterCount <= 32) {
    return 42;
  }
  if (characterCount <= 64) {
    return 32;
  }
  if (characterCount <= 120) {
    return 26;
  }
  return 20;
}

/// A white page filled by one large message.
class LargeTextScreen extends StatefulWidget {
  const LargeTextScreen({super.key, required this.message});

  /// The message the user wants the other person to read.
  final String message;

  @override
  State<LargeTextScreen> createState() => _LargeTextScreenState();
}

/// Holds whether the message is turned upside down.
class _LargeTextScreenState extends State<LargeTextScreen> {
  /// True while the message is turned upside down.
  bool _isFlipped = false;

  /// Turns the message upside down, and back again.
  void _toggleFlip() {
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  /// Closes the page and goes back to the page that opened it.
  void _closePage() {
    Navigator.pop(context);
  }

  /// Builds the message text at the size that fits this message.
  Widget _buildMessageText() {
    return Text(
      widget.message,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: fontSizeForLength(widget.message.length),
        fontWeight: FontWeight.bold,
        height: 1.1,
      ),
    );
  }

  /// Builds the message, turned upside down when Flip is on.
  Widget _buildFlippableMessage() {
    Widget messageText = _buildMessageText();
    if (_isFlipped) {
      // quarterTurns 2 is half a circle, which is exactly upside down.
      return RotatedBox(quarterTurns: 2, child: messageText);
    }
    return messageText;
  }

  /// Builds the tappable area that holds the message.
  Widget _buildMessageArea() {
    return Expanded(
      child: GestureDetector(
        onTap: _closePage,
        child: Container(
          // A transparent color still catches taps, which lets the user
          // close the page by tapping anywhere around the message.
          color: Colors.transparent,
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Center(
            child: SingleChildScrollView(child: _buildFlippableMessage()),
          ),
        ),
      ),
    );
  }

  /// Builds the Flip and Close buttons at the bottom of the page.
  Widget _buildButtonRow() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedActionButton(
              label: 'Flip 180°',
              icon: Icons.screen_rotation_alt_outlined,
              onPressed: _toggleFlip,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedActionButton(
              label: 'Close',
              icon: Icons.close,
              onPressed: _closePage,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(children: [_buildMessageArea(), _buildButtonRow()]),
      ),
    );
  }
}
