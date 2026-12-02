// The plain data class for one line of the call history.
// The call screen writes one of these when a call ends, and the Calls tab
// of the Connect page lists them.

import 'package:final_project/data/time_format.dart';

/// One finished call.
class CallRecord {
  const CallRecord({
    required this.contactId,
    required this.isVideo,
    required this.isOutgoing,
    required this.durationSeconds,
    required this.time,
  });

  /// Which contact the call was with.
  final String contactId;

  /// True for a video call, false for a voice call.
  final bool isVideo;

  /// True when the user started the call.
  final bool isOutgoing;

  /// How long the call lasted, in seconds.
  final int durationSeconds;

  /// When the call ended.
  final DateTime time;

  /// Returns 'Video call' or 'Voice call'.
  String kindText() {
    if (isVideo) {
      return 'Video call';
    }
    return 'Voice call';
  }

  /// Returns 'Outgoing' or 'Incoming'.
  String directionText() {
    if (isOutgoing) {
      return 'Outgoing';
    }
    return 'Incoming';
  }

  /// Returns the length of the call as mm:ss.
  String lengthText() {
    return durationText(durationSeconds);
  }

  /// Returns the time of day the call ended.
  String clockTime() {
    return clockTimeOf(time);
  }
}
