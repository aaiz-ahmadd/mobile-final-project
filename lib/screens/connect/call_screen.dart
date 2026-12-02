// The call screen. The connection itself is simulated, which the status
// line says, because real calls need WebRTC and a server. Everything the
// user can do here is real: the call timer runs, the draft is shared into
// the captions, the in-call chat writes into the same chat thread, and
// ending the call leaves a call record and a transcript behind.

// Timer comes from dart:async and counts the seconds of the call.
import 'dart:async';

import 'package:flutter/material.dart';

import 'package:final_project/data/chat_store.dart';
import 'package:final_project/data/time_format.dart';
import 'package:final_project/models/call_record.dart';
import 'package:final_project/models/chat_message.dart';
import 'package:final_project/models/contact.dart';
import 'package:final_project/screens/connect/call_cards.dart';
import 'package:final_project/screens/connect/call_controls.dart';
import 'package:final_project/screens/connect/call_video_area.dart';
import 'package:final_project/theme/app_colors.dart';

/// The caption the other person "says" when the call starts. It is sample
/// text, because speech to text is not in this version yet.
const String sampleCaption = 'Hi Alex, how are you?';

/// The call page of one contact.
class CallScreen extends StatefulWidget {
  const CallScreen({super.key, required this.contact, required this.isVideo});

  /// The person being called.
  final Contact contact;

  /// True for a video call, false for a voice call.
  final bool isVideo;

  @override
  State<CallScreen> createState() => _CallScreenState();
}

/// Holds everything that changes during a call: the timer, the switches, the draft, the captions and the transcript.
class _CallScreenState extends State<CallScreen> {
  /// Holds the draft the signs will fill in later.
  final TextEditingController _draftController = TextEditingController();

  /// Holds what the user types in the in-call chat.
  final TextEditingController _chatController = TextEditingController();

  /// The timer that counts one second of the call at a time.
  Timer? _callTimer;

  /// How long the call has been running, in seconds.
  int _seconds = 0;

  /// True while the microphone is on.
  bool _isMicrophoneOn = true;

  /// True while the camera is on.
  bool _isCameraOn = true;

  /// True while the sign recognition card is shown.
  bool _areSignsOn = true;

  /// True while the caption card is shown.
  bool _areCaptionsOn = true;

  /// What the recognition card says about the draft.
  String _recognitionStatus = 'Recognizing…';

  /// The captions and shared signs, newest last.
  final List<String> _captionLines = [];

  /// The same lines with the time in front, saved when the call ends.
  final List<String> _transcriptLines = [];

  /// True once the call has been written into the chat and the history,
  /// so it can never be saved twice.
  bool _isCallSaved = false;

  @override
  void initState() {
    super.initState();
    _captionLines.add('${widget.contact.name} (speech): $sampleCaption');
    _transcriptLines.add(
      '00:00 ${widget.contact.name} (speech): $sampleCaption',
    );
    _startCallTimer();
  }

  @override
  void dispose() {
    _stopCallTimer();
    // End call already saves the call. This second call catches the user
    // leaving with the back button of the phone instead, and the flag
    // inside makes sure the call is only saved once.
    _saveFinishedCall();
    _draftController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  /// Stops the call timer if it is still running.
  void _stopCallTimer() {
    if (_callTimer != null) {
      // The timer exists here, so it is safe to use it.
      _callTimer!.cancel();
      _callTimer = null;
    }
  }

  /// Counts the seconds of the call.
  void _startCallTimer() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      setState(() {
        _seconds = _seconds + 1;
      });
    });
  }

  /// Writes the call into the call history and leaves a summary with the
  /// transcript in the chat. It does nothing the second time it is called.
  void _saveFinishedCall() {
    if (_isCallSaved) {
      return;
    }
    _isCallSaved = true;
    DateTime endTime = DateTime.now();
    ChatStore.instance.addCallRecord(
      CallRecord(
        contactId: widget.contact.id,
        isVideo: widget.isVideo,
        isOutgoing: true,
        durationSeconds: _seconds,
        time: endTime,
      ),
    );
    ChatStore.instance.addMessage(
      widget.contact.id,
      ChatMessage(
        type: messageTypeCallSummary,
        text: 'Call with ${widget.contact.name}',
        isMine: true,
        time: endTime,
        isVideoCall: widget.isVideo,
        callDurationSeconds: _seconds,
        transcriptLines: _transcriptLines,
      ),
    );
  }

  /// Shows one short message at the bottom of the screen.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Switches the microphone.
  void _toggleMicrophone() {
    setState(() {
      _isMicrophoneOn = !_isMicrophoneOn;
    });
  }

  /// Switches the camera.
  void _toggleCamera() {
    setState(() {
      _isCameraOn = !_isCameraOn;
    });
  }

  /// Switches the sign recognition card.
  void _toggleSigns() {
    setState(() {
      _areSignsOn = !_areSignsOn;
    });
  }

  /// Switches the caption card.
  void _toggleCaptions() {
    setState(() {
      _areCaptionsOn = !_areCaptionsOn;
    });
  }

  /// Saves the call and closes the call screen. Saving happens before the
  /// pop, so the chat underneath already has the summary when it redraws.
  void _endCall() {
    _stopCallTimer();
    _saveFinishedCall();
    Navigator.pop(context);
  }

  /// Keeps the draft status in step with what the user typed.
  void _onDraftChanged(String text) {
    setState(() {
      if (text.trim().isEmpty) {
        _recognitionStatus = 'Recognizing…';
        return;
      }
      _recognitionStatus = 'Draft ready';
    });
  }

  /// Sends the draft to the other person as a caption line.
  void _confirmAndShare() {
    String draft = _draftController.text.trim();
    if (draft.isEmpty) {
      _showMessage('The draft is empty');
      return;
    }
    _draftController.clear();
    setState(() {
      _captionLines.add('You (signs): $draft');
      _transcriptLines.add('${durationText(_seconds)} You (signs): $draft');
      _recognitionStatus = 'Sent ✓';
    });
  }

  /// Sends a chat message while the call is running.
  void _sendChatMessage() {
    String text = _chatController.text.trim();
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
      ),
    );
    _chatController.clear();
    setState(() {
      _transcriptLines.add('${durationText(_seconds)} You (chat): $text');
    });
  }

  /// Returns the newest caption line, or a short wait line.
  String _latestCaption() {
    if (_captionLines.isEmpty) {
      return 'Waiting for the first caption…';
    }
    return _captionLines[_captionLines.length - 1];
  }

  /// Builds the status line at the top of the page.
  Widget _buildStatusLine() {
    return Text(
      '${widget.contact.name} · Simulated connection · '
      '${durationText(_seconds)}',
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  /// Builds the two control rows at the bottom of the page.
  Widget _buildControls() {
    return CallControls(
      isMicrophoneOn: _isMicrophoneOn,
      isCameraOn: _isCameraOn,
      areSignsOn: _areSignsOn,
      areCaptionsOn: _areCaptionsOn,
      onMicrophoneTapped: _toggleMicrophone,
      onCameraTapped: _toggleCamera,
      onFlipTapped: () => _showMessage('Camera is coming soon'),
      onEndCallTapped: _endCall,
      onSignsTapped: _toggleSigns,
      onCaptionsTapped: _toggleCaptions,
    );
  }

  /// Builds the scrolling body of the page.
  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusLine(),
          const SizedBox(height: 12),
          CallVideoArea(
            contact: widget.contact,
            isVideo: widget.isVideo,
            isCameraOn: _isCameraOn,
          ),
          const SizedBox(height: 12),
          if (_areSignsOn)
            CallRecognitionCard(
              draftController: _draftController,
              status: _recognitionStatus,
              onDraftChanged: _onDraftChanged,
              onConfirmTapped: _confirmAndShare,
            ),
          if (_areSignsOn) const SizedBox(height: 12),
          if (_areCaptionsOn)
            CallCaptionCard(
              contactName: widget.contact.name,
              latestCaption: _latestCaption(),
            ),
          if (_areCaptionsOn) const SizedBox(height: 12),
          CallChatPanel(
            contactName: widget.contact.name,
            messages: ChatStore.instance.messagesFor(widget.contact.id),
            chatController: _chatController,
            onSendTapped: _sendChatMessage,
          ),
          const SizedBox(height: 12),
          _buildControls(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.headerDark,
        foregroundColor: Colors.white,
        title: Text(_callTitle()),
      ),
      body: _buildBody(),
    );
  }

  /// Returns the title of the app bar.
  String _callTitle() {
    if (widget.isVideo) {
      return 'Video call';
    }
    return 'Voice call';
  }
}
