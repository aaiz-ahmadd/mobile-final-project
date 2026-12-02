// The detail page of one sign: the frame viewer with its Previous, Next
// and Replay buttons, the category and hands tags, the placeholder notes
// and steps, and the Favorite, Try this sign, Send to chat and Compare
// buttons. Replay uses a Timer, which is cancelled in dispose().

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:final_project/data/chat_store.dart';
import 'package:final_project/data/favorites_store.dart';
import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/chat_message.dart';
import 'package:final_project/models/contact.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/screens/dictionary/compare_screen.dart';
import 'package:final_project/screens/learn/camera_practice_screen.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/contact_picker_sheet.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/section_label.dart';
import 'package:final_project/widgets/sign_placeholder_image.dart';
import 'package:final_project/widgets/tag_pill.dart';

/// The page that shows everything we know about one sign.
class SignDetailScreen extends StatefulWidget {
  const SignDetailScreen({super.key, required this.sign});

  /// The sign the user tapped in the dictionary grid.
  final Sign sign;

  @override
  State<SignDetailScreen> createState() => _SignDetailScreenState();
}

/// Holds the frame on screen, the favorite state and the replay timer.
class _SignDetailScreenState extends State<SignDetailScreen> {
  /// Which frame is on screen, counting from 0.
  int _frameIndex = 0;

  /// True while this sign is in the favorites list.
  bool _isFavorite = false;

  /// The timer that steps through the frames during Replay.
  Timer? _replayTimer;

  @override
  void initState() {
    super.initState();
    _isFavorite = FavoritesStore.instance.isFavorite(widget.sign.id);
  }

  @override
  void dispose() {
    _stopReplay();
    super.dispose();
  }

  /// Stops the replay timer if one is running.
  void _stopReplay() {
    if (_replayTimer != null) {
      // The timer exists here, so it is safe to use it.
      _replayTimer!.cancel();
      _replayTimer = null;
    }
  }

  /// Goes back one frame.
  void _showPreviousFrame() {
    _stopReplay();
    setState(() {
      _frameIndex = _frameIndex - 1;
    });
  }

  /// Goes forward one frame.
  void _showNextFrame() {
    _stopReplay();
    setState(() {
      _frameIndex = _frameIndex + 1;
    });
  }

  /// Starts at frame 1 again and steps through the frames once per second.
  void _startReplay() {
    _stopReplay();
    setState(() {
      _frameIndex = 0;
    });
    _replayTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (_frameIndex >= widget.sign.frameCount - 1) {
        // The last frame is on screen, so the replay is finished.
        _stopReplay();
        return;
      }
      setState(() {
        _frameIndex = _frameIndex + 1;
      });
    });
  }

  /// Returns the Previous action, or null at the first frame so the
  /// button greys out instead of doing nothing.
  VoidCallback? _previousFrameAction() {
    if (_frameIndex <= 0) {
      return null;
    }
    return _showPreviousFrame;
  }

  /// Returns the Next action, or null at the last frame.
  VoidCallback? _nextFrameAction() {
    if (_frameIndex >= widget.sign.frameCount - 1) {
      return null;
    }
    return _showNextFrame;
  }

  /// Adds or removes this sign from the favorites and tells the user.
  void _toggleFavorite() {
    bool isNowFavorite = FavoritesStore.instance.toggleFavorite(widget.sign.id);
    setState(() {
      _isFavorite = isNowFavorite;
    });
    if (isNowFavorite) {
      _showMessage('Added to favorites');
      return;
    }
    _showMessage('Removed from favorites');
  }

  /// Opens the compare page with this sign and the next look-alike sign.
  void _openCompareWithSimilar() {
    Sign? otherSign = nextSignInCompareGroup(widget.sign);
    if (otherSign == null) {
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          // otherSign is not null here, because of the check above.
          return CompareScreen(leftSign: widget.sign, rightSign: otherSign);
        },
      ),
    );
  }

  /// Opens the camera practice page for a letter. Words have no practice
  /// page yet, because the sign model only knows the 26 letters.
  void _tryThisSign() {
    if (widget.sign.category != 'alphabet') {
      _showMessage('Practice is available for letters only');
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return CameraPracticeScreen(letter: widget.sign.label);
        },
      ),
    );
  }

  /// Sends this sign to one chat of the Connect tab as a sign card.
  Future<void> _sendToChat() async {
    Contact? contact = await showContactPicker(context);
    if (!mounted) {
      return;
    }
    if (contact == null) {
      // The user closed the sheet, or they are not signed in and the
      // picker has already told them so.
      return;
    }
    ChatStore.instance.addMessage(
      contact.id,
      ChatMessage(
        type: messageTypeAslCard,
        text: widget.sign.label,
        isMine: true,
        time: DateTime.now(),
        signId: widget.sign.id,
      ),
    );
    _showMessage('Sent to ${contact.name}');
  }

  /// Shows one short message at the bottom of the screen.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Returns the text of the Favorite button.
  String _favoriteLabel() {
    if (_isFavorite) {
      return 'Saved';
    }
    return 'Favorite';
  }

  /// Returns the heart icon, filled once the sign is saved.
  IconData _favoriteIcon() {
    if (_isFavorite) {
      return Icons.favorite;
    }
    return Icons.favorite_border;
  }

  /// Builds the big picture area with its frame caption.
  Widget _buildFrameViewer() {
    return AppCard(
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: Center(
              child: SignPlaceholderImage(label: widget.sign.label),
            ),
          ),
          // Letters are a single frame, so they need no frame caption.
          if (widget.sign.frameCount > 1)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Frame ${_frameIndex + 1} of ${widget.sign.frameCount}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Builds the Previous, Next and Replay buttons of the frame viewer.
  Widget _buildFrameControls() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedActionButton(
                label: 'Previous frame',
                onPressed: _previousFrameAction(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedActionButton(
                label: 'Next frame',
                onPressed: _nextFrameAction(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedActionButton(
            label: 'Replay',
            icon: Icons.replay,
            onPressed: _startReplay,
          ),
        ),
      ],
    );
  }

  /// Builds the two tags under the picture.
  Widget _buildTags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        TagPill(text: categoryTagLabel(widget.sign.category)),
        TagPill(text: handsTagLabel(widget.sign.hands)),
      ],
    );
  }

  /// Builds one numbered row for every step of the sign.
  List<Widget> _buildStepRows() {
    List<Widget> rows = [];
    for (int index = 0; index < widget.sign.steps.length; index++) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${index + 1}.  ',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Expanded(child: Text(widget.sign.steps[index])),
            ],
          ),
        ),
      );
    }
    return rows;
  }

  /// Builds the "How to sign" card with the notes and the steps.
  Widget _buildHowToCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'How to sign'),
          const SizedBox(height: 8),
          Text(
            widget.sign.notes,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: _buildStepRows(),
          ),
        ],
      ),
    );
  }

  /// Builds the action buttons under the notes.
  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedActionButton(
                label: _favoriteLabel(),
                icon: _favoriteIcon(),
                onPressed: _toggleFavorite,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedActionButton(
                label: 'Try this sign',
                onPressed: _tryThisSign,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedActionButton(
            label: 'Send to chat',
            icon: Icons.send_outlined,
            onPressed: _sendToChat,
          ),
        ),
        // Only signs that have look-alike signs can be compared.
        if (widget.sign.compareGroup.isNotEmpty) const SizedBox(height: 12),
        if (widget.sign.compareGroup.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: OutlinedActionButton(
              label: 'Compare with similar',
              icon: Icons.compare_arrows,
              onPressed: _openCompareWithSimilar,
            ),
          ),
      ],
    );
  }

  /// Builds the scrolling body under the page header.
  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFrameViewer(),
          const SizedBox(height: 12),
          // The frame buttons make no sense for a one frame letter.
          if (widget.sign.frameCount > 1) _buildFrameControls(),
          if (widget.sign.frameCount > 1) const SizedBox(height: 12),
          _buildTags(),
          const SizedBox(height: 12),
          _buildHowToCard(),
          const SizedBox(height: 12),
          _buildActionButtons(),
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
            title: widget.sign.label,
            pageKey: 'dictionary',
            showBackButton: true,
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
