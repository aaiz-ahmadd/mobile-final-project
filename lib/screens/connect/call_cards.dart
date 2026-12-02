// The three cards in the middle of the call screen: the sign recognition
// draft, the captions of the other person and the chat panel. They are
// kept here so call_screen.dart stays short. Each one only draws what the
// call screen hands it and reports taps back with a callback.

import 'package:flutter/material.dart';

import 'package:final_project/models/chat_message.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/tag_pill.dart';

/// The card that the sign model will fill in later. Until then the user
/// can type in the draft field, which is why it carries a Demo tag.
class CallRecognitionCard extends StatelessWidget {
  const CallRecognitionCard({
    super.key,
    required this.draftController,
    required this.status,
    required this.onDraftChanged,
    required this.onConfirmTapped,
  });

  /// Holds the draft text.
  final TextEditingController draftController;

  /// 'Recognizing…', 'Draft ready' or 'Sent ✓'.
  final String status;

  /// Called on every key press in the draft field.
  final void Function(String text) onDraftChanged;

  /// Shares the draft with the other person.
  final VoidCallback onConfirmTapped;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionLabel(text: 'My recognition')),
              const TagPill(text: 'Demo'),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Mode: Alphabet · $status',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: draftController,
            onChanged: onDraftChanged,
            decoration: const InputDecoration(
              labelText: 'Draft',
              hintText: 'Type to try it, signs will fill this later',
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: 'Confirm & Share',
              icon: Icons.check,
              onPressed: onConfirmTapped,
            ),
          ),
        ],
      ),
    );
  }
}

/// The card with the newest caption of the other person. The first line is
/// sample text, because speech to text is not in this version yet.
class CallCaptionCard extends StatelessWidget {
  const CallCaptionCard({
    super.key,
    required this.contactName,
    required this.latestCaption,
  });

  /// The name of the other person.
  final String contactName;

  /// The newest caption line.
  final String latestCaption;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: SectionLabel(text: '$contactName · Speech captions'),
              ),
              const TagPill(text: 'Sample caption'),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            latestCaption,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// The panel that can be opened during a call to read and write chat
/// messages. The messages are the real messages of that chat.
class CallChatPanel extends StatelessWidget {
  const CallChatPanel({
    super.key,
    required this.contactName,
    required this.messages,
    required this.chatController,
    required this.onSendTapped,
  });

  /// The name of the other person.
  final String contactName;

  /// The messages of this chat, oldest first.
  final List<ChatMessage> messages;

  /// Holds what the user types in the panel.
  final TextEditingController chatController;

  /// Sends what the user typed.
  final VoidCallback onSendTapped;

  /// Builds one line of the chat list.
  Widget _buildChatLine(ChatMessage message) {
    String who = contactName;
    if (message.isMine) {
      who = 'You';
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        '${message.clockTime()} $who: ${message.text}',
        style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
      ),
    );
  }

  /// Builds the newest few lines of the chat.
  List<Widget> _buildChatLines() {
    List<Widget> lines = [];
    if (messages.isEmpty) {
      lines.add(
        const Text(
          'No messages in this chat yet.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
      );
      return lines;
    }
    // Only the last four lines are shown, so the panel stays small.
    int firstIndex = messages.length - 4;
    if (firstIndex < 0) {
      firstIndex = 0;
    }
    for (int index = firstIndex; index < messages.length; index++) {
      lines.add(_buildChatLine(messages[index]));
    }
    return lines;
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        title: const Text('Chat during call'),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _buildChatLines(),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: chatController,
                  decoration: const InputDecoration(
                    hintText: 'Type a message…',
                  ),
                ),
              ),
              IconButton(
                onPressed: onSendTapped,
                icon: const Icon(Icons.send, color: AppColors.primary),
                tooltip: 'Send in call',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
