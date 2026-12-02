// The plain data class for one message in a chat.
// One class covers the three kinds of message we send: a typed text, a
// shared sign card and the summary a finished call leaves behind. The
// fields a kind does not use simply stay empty.

import 'package:final_project/data/time_format.dart';

/// A message the user typed or shared.
const String messageTypeText = 'text';

/// A message that carries one sign from the dictionary.
const String messageTypeAslCard = 'aslCard';

/// The summary a finished call leaves in the chat.
const String messageTypeCallSummary = 'callSummary';

/// One message of one chat.
class ChatMessage {
  const ChatMessage({
    required this.type,
    required this.text,
    required this.isMine,
    required this.time,
    this.signId = '',
    this.replyToText = '',
    this.callDurationSeconds = 0,
    this.isVideoCall = false,
    this.transcriptLines = const [],
  });

  /// 'text', 'aslCard' or 'callSummary'.
  final String type;

  /// The text of the message, or the title of a call summary.
  final String text;

  /// True for a message the user sent, which is drawn on the right.
  final bool isMine;

  /// When the message was sent.
  final DateTime time;

  /// The sign id of an aslCard message, for example 'thank_you'.
  final String signId;

  /// The message this one replies to, or '' when it replies to nothing.
  final String replyToText;

  /// How long the call lasted, for a callSummary message.
  final int callDurationSeconds;

  /// True when a callSummary message came from a video call.
  final bool isVideoCall;

  /// The lines of the call transcript, for a callSummary message.
  final List<String> transcriptLines;

  /// Returns the time as hh:mm, for example '09:05'.
  String clockTime() {
    return clockTimeOf(time);
  }

  /// Returns the title of a call summary, for example 'Video call · 02:14'.
  String callSummaryTitle() {
    String kind = 'Voice call';
    if (isVideoCall) {
      kind = 'Video call';
    }
    return '$kind · ${durationText(callDurationSeconds)}';
  }
}
