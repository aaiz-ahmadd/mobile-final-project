// One message bubble of a chat. It draws the three kinds of message we
// have: a typed text, a shared sign card and the summary of a finished
// call. The bubble sits on the right for the user's own messages and on
// the left for the other person's.

import 'package:flutter/material.dart';

import 'package:final_project/models/chat_message.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/sign_placeholder_image.dart';

/// A chat bubble with one message inside.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.onLongPress,
    required this.onSignTapped,
    required this.onTranscriptTapped,
  });

  /// The message this bubble shows.
  final ChatMessage message;

  /// Opens the Reply, Read aloud and Copy sheet.
  final VoidCallback onLongPress;

  /// Opens the dictionary page of a shared sign card.
  final VoidCallback onSignTapped;

  /// Opens the transcript of a call summary.
  final VoidCallback onTranscriptTapped;

  /// Returns where in the row the bubble sits.
  Alignment _bubbleAlignment() {
    if (message.isMine) {
      return Alignment.centerRight;
    }
    return Alignment.centerLeft;
  }

  /// Returns the background color of the bubble.
  Color _bubbleColor() {
    if (message.isMine) {
      return AppColors.primaryDark;
    }
    return AppColors.surface;
  }

  /// Returns the text color that can be read on the bubble.
  Color _textColor() {
    if (message.isMine) {
      return Colors.white;
    }
    return AppColors.textPrimary;
  }

  /// Returns the color of the time under the message.
  Color _timeColor() {
    if (message.isMine) {
      return Colors.white70;
    }
    return AppColors.textMuted;
  }

  /// Builds the quoted line of a message that replies to another one.
  Widget _buildReplyQuote() {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        message.replyToText,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.primaryDark, fontSize: 12),
      ),
    );
  }

  /// Builds the small sign picture of a shared sign card.
  Widget _buildSignCard() {
    return GestureDetector(
      onTap: onSignTapped,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: SignPlaceholderImage(label: message.text, isCompact: true),
          ),
          const SizedBox(height: 6),
          Text(
            'Sign card: ${message.text}',
            style: TextStyle(
              color: _textColor(),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            'Tap to open it in the dictionary',
            style: TextStyle(color: _timeColor(), fontSize: 11),
          ),
        ],
      ),
    );
  }

  /// Builds the summary of a finished call.
  Widget _buildCallSummary() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.call_end, size: 16, color: _textColor()),
            const SizedBox(width: 6),
            // Expanded keeps the title inside the bubble, even when the
            // phone is set to a very large text size.
            Expanded(
              child: Text(
                message.callSummaryTitle(),
                style: TextStyle(
                  color: _textColor(),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        OutlinedButton(
          onPressed: onTranscriptTapped,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            side: const BorderSide(color: AppColors.border),
            minimumSize: const Size(0, 40),
            textStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: const Text('View transcript'),
        ),
      ],
    );
  }

  /// Builds the plain text of a typed message.
  Widget _buildText() {
    return Text(
      message.text,
      style: TextStyle(color: _textColor(), fontSize: 15),
    );
  }

  /// Builds the part of the bubble that depends on the kind of message.
  Widget _buildContent() {
    if (message.type == messageTypeAslCard) {
      return _buildSignCard();
    }
    if (message.type == messageTypeCallSummary) {
      return _buildCallSummary();
    }
    return _buildText();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: _bubbleAlignment(),
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(10),
          constraints: const BoxConstraints(maxWidth: 280),
          decoration: BoxDecoration(
            color: _bubbleColor(),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (message.replyToText.isNotEmpty) _buildReplyQuote(),
              _buildContent(),
              const SizedBox(height: 4),
              Text(
                message.clockTime(),
                style: TextStyle(color: _timeColor(), fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
