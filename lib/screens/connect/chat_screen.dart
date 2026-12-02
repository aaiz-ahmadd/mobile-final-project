// One chat with one contact: the messages, the long press actions, the
// reply preview and the composer with its Attach sheet. Nothing is sent
// over a network, so the messages are only kept on this phone and the page
// says so with a Sample data tag.

// Clipboard comes from flutter/services.dart and copies a message.
import 'package:flutter/services.dart';

import 'package:flutter/material.dart';

import 'package:final_project/data/chat_store.dart';
import 'package:final_project/data/phrase_store.dart';
import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/chat_message.dart';
import 'package:final_project/models/contact.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/screens/connect/call_screen.dart';
import 'package:final_project/screens/dictionary/sign_detail_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/message_bubble.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/tag_pill.dart';

/// The chat page of one contact.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.contact});

  /// The person this chat is with.
  final Contact contact;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

/// Holds the message being typed and the message being replied to.
class _ChatScreenState extends State<ChatScreen> {
  /// Holds the message the user is typing.
  final TextEditingController _composerController = TextEditingController();

  /// The message being replied to, or '' when this is a normal message.
  String _replyToText = '';

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  /// Shows one short message at the bottom of the screen.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Sends what the user typed, with the quoted reply if there is one.
  void _sendTypedMessage() {
    String text = _composerController.text.trim();
    if (text.isEmpty) {
      _showMessage('Write a message first');
      return;
    }
    ChatStore.instance.addMessage(
      widget.contact.id,
      ChatMessage(
        type: messageTypeText,
        text: text,
        isMine: true,
        time: DateTime.now(),
        replyToText: _replyToText,
      ),
    );
    _composerController.clear();
    setState(() {
      _replyToText = '';
    });
  }

  /// Opens the Reply, Read aloud and Copy sheet of one message.
  void _openMessageActions(ChatMessage message) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.reply),
                title: const Text('Reply'),
                onTap: () => _startReply(sheetContext, message),
              ),
              ListTile(
                leading: const Icon(Icons.volume_up_outlined),
                title: const Text('Read aloud'),
                onTap: () => _readAloud(sheetContext),
              ),
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: const Text('Copy'),
                onTap: () => _copyMessage(sheetContext, message),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Closes the sheet and shows the quoted preview above the composer.
  void _startReply(BuildContext sheetContext, ChatMessage message) {
    Navigator.pop(sheetContext);
    setState(() {
      _replyToText = message.text;
    });
  }

  /// Closes the sheet and says that reading aloud is not ready.
  void _readAloud(BuildContext sheetContext) {
    Navigator.pop(sheetContext);
    _showMessage('Speaking aloud is coming soon');
  }

  /// Closes the sheet and copies the message to the clipboard.
  void _copyMessage(BuildContext sheetContext, ChatMessage message) {
    Navigator.pop(sheetContext);
    Clipboard.setData(ClipboardData(text: message.text));
    _showMessage('Copied');
  }

  /// Forgets the message being replied to.
  void _cancelReply() {
    setState(() {
      _replyToText = '';
    });
  }

  /// Opens the Attach sheet with its two sharing choices.
  void _openAttachSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.back_hand_outlined),
                title: const Text('Share ASL card'),
                onTap: () => _openSignPicker(sheetContext),
              ),
              ListTile(
                leading: const Icon(Icons.bookmark_border),
                title: const Text('Share saved phrase'),
                onTap: () => _openPhrasePicker(sheetContext),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Closes the Attach sheet and opens the list of signs.
  void _openSignPicker(BuildContext attachContext) {
    Navigator.pop(attachContext);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: SectionLabel(text: 'Pick a sign'),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: allSigns.length,
                  itemBuilder: (BuildContext listContext, int index) {
                    Sign sign = allSigns[index];
                    return ListTile(
                      title: Text(sign.label),
                      subtitle: Text(categoryTagLabel(sign.category)),
                      onTap: () => _sendSignCard(sheetContext, sign),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Closes the sheet and sends one sign as a card.
  void _sendSignCard(BuildContext sheetContext, Sign sign) {
    Navigator.pop(sheetContext);
    ChatStore.instance.addMessage(
      widget.contact.id,
      ChatMessage(
        type: messageTypeAslCard,
        text: sign.label,
        isMine: true,
        time: DateTime.now(),
        signId: sign.id,
      ),
    );
    setState(() {});
  }

  /// Closes the Attach sheet and opens the list of saved phrases.
  void _openPhrasePicker(BuildContext attachContext) {
    Navigator.pop(attachContext);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (BuildContext sheetContext) {
        List<String> phrases = PhraseStore.instance.savedPhrases;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: SectionLabel(text: 'Pick a saved phrase'),
              ),
              if (phrases.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No saved phrases yet. Save one on the SOS page.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 14),
                  ),
                ),
              if (phrases.isNotEmpty)
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: phrases.length,
                    itemBuilder: (BuildContext listContext, int index) {
                      String phrase = phrases[index];
                      return ListTile(
                        title: Text(phrase),
                        onTap: () => _sendPhrase(sheetContext, phrase),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Closes the sheet and sends a saved phrase as a normal message.
  void _sendPhrase(BuildContext sheetContext, String phrase) {
    Navigator.pop(sheetContext);
    ChatStore.instance.addMessage(
      widget.contact.id,
      ChatMessage(
        type: messageTypeText,
        text: phrase,
        isMine: true,
        time: DateTime.now(),
      ),
    );
    setState(() {});
  }

  /// Opens the dictionary page of a shared sign card.
  void _openSignDetail(ChatMessage message) {
    Sign? sign = findSignById(message.signId);
    if (sign == null) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          // sign is not null here, because of the check above.
          return SignDetailScreen(sign: sign);
        },
      ),
    );
  }

  /// Shows the transcript lines of a finished call.
  void _showTranscript(ChatMessage message) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Call transcript'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildTranscriptRows(message),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  /// Builds one row for every line of a call transcript.
  List<Widget> _buildTranscriptRows(ChatMessage message) {
    List<Widget> rows = [];
    if (message.transcriptLines.isEmpty) {
      rows.add(const Text('This call has no transcript lines.'));
      return rows;
    }
    for (String line in message.transcriptLines) {
      rows.add(
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(line)),
      );
    }
    return rows;
  }

  /// Builds the avatar, the name and the status line of the app bar.
  Widget _buildAppBarTitle() {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: Text(
            widget.contact.initials(),
            style: const TextStyle(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.contact.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, color: Colors.white),
              ),
              Text(
                widget.contact.statusLine,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: Colors.white70),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Builds the caption that says the messages are only sample data.
  Widget _buildSampleDataBar() {
    return Container(
      width: double.infinity,
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const TagPill(text: 'Sample data'),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Messages stay on this phone. No server yet.',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the list of messages, newest at the bottom.
  Widget _buildMessageList(List<ChatMessage> messages) {
    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (BuildContext listContext, int index) {
        // The list is reversed, so the last message is drawn first.
        ChatMessage message = messages[messages.length - 1 - index];
        return MessageBubble(
          message: message,
          onLongPress: () => _openMessageActions(message),
          onSignTapped: () => _openSignDetail(message),
          onTranscriptTapped: () => _showTranscript(message),
        );
      },
    );
  }

  /// Builds the message shown when a chat has no messages yet.
  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'No messages yet. Say hello.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 14),
        ),
      ),
    );
  }

  /// Builds the quoted preview shown above the composer while replying.
  Widget _buildReplyPreview() {
    return Container(
      width: double.infinity,
      color: AppColors.primaryLight,
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Replying to: $_replyToText',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontSize: 12,
              ),
            ),
          ),
          IconButton(
            onPressed: _cancelReply,
            icon: const Icon(Icons.close, size: 18),
            tooltip: 'Cancel reply',
          ),
        ],
      ),
    );
  }

  /// Builds the Attach button, the text field and the Send button.
  Widget _buildComposer() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            IconButton(
              onPressed: _openAttachSheet,
              icon: const Icon(Icons.attach_file),
              tooltip: 'Attach',
            ),
            Expanded(
              child: TextField(
                controller: _composerController,
                decoration: const InputDecoration(hintText: 'Type a message…'),
              ),
            ),
            IconButton(
              onPressed: _sendTypedMessage,
              icon: const Icon(Icons.send, color: AppColors.primary),
              tooltip: 'Send',
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the two call buttons of the app bar.
  List<Widget> _buildCallButtons() {
    return [
      IconButton(
        onPressed: () => _startCall(false),
        icon: const Icon(Icons.call),
        tooltip: 'Voice call',
      ),
      IconButton(
        onPressed: () => _startCall(true),
        icon: const Icon(Icons.videocam),
        tooltip: 'Video call',
      ),
    ];
  }

  /// Opens the call screen, then refreshes the chat, because a finished
  /// call leaves a summary message in this thread.
  Future<void> _startCall(bool isVideo) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return CallScreen(contact: widget.contact, isVideo: isVideo);
        },
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    List<ChatMessage> messages = ChatStore.instance.messagesFor(
      widget.contact.id,
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.headerDark,
        foregroundColor: Colors.white,
        title: _buildAppBarTitle(),
        actions: _buildCallButtons(),
      ),
      body: Column(
        children: [
          _buildSampleDataBar(),
          if (messages.isEmpty) Expanded(child: _buildEmptyState()),
          if (messages.isNotEmpty) Expanded(child: _buildMessageList(messages)),
          if (_replyToText.isNotEmpty) _buildReplyPreview(),
          _buildComposer(),
        ],
      ),
    );
  }
}
