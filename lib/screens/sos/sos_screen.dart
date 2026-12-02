// The SOS tab: the red I AM DEAF badge, the big message canvas, the quick
// phrase grid and the red Emergency button. Everything here works offline,
// because this is the page our user needs in a hurry. Speaking aloud,
// calling and texting need packages we cannot add yet, so they say so.

import 'package:flutter/material.dart';

import 'package:final_project/data/phrase_data.dart';
import 'package:final_project/data/phrase_store.dart';
import 'package:final_project/data/profile_store.dart';
import 'package:final_project/screens/shared/fingerspell_screen.dart';
import 'package:final_project/screens/shared/large_text_screen.dart';
import 'package:final_project/screens/sos/emergency_sheet.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/phrase_button.dart';
import 'package:final_project/widgets/section_label.dart';

/// The Emergency Communicator page.
class SosScreen extends StatefulWidget {
  const SosScreen({super.key});

  @override
  State<SosScreen> createState() => _SosScreenState();
}

/// Holds the message, the flip state and the chosen phrase category.
class _SosScreenState extends State<SosScreen> {
  /// Holds the message the user typed or picked.
  final TextEditingController _messageController = TextEditingController();

  /// The current message, kept separately so the build method can use it.
  String _messageText = '';

  /// True while the message canvas is turned upside down.
  bool _isFlipped = false;

  /// The selected phrase chip, for example 'general' or 'saved'.
  String _selectedCategory = 'general';

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  /// Keeps the typed text and redraws the canvas on every key press.
  void _onMessageChanged(String text) {
    setState(() {
      _messageText = text;
    });
  }

  /// Puts a quick phrase on the canvas and in the text field.
  void _onPhraseTapped(String phrase) {
    _messageController.text = phrase;
    setState(() {
      _messageText = phrase;
    });
  }

  /// Switches the phrase category chip.
  void _onCategorySelected(String categoryId) {
    setState(() {
      _selectedCategory = categoryId;
    });
  }

  /// Turns the message canvas upside down, and back again.
  void _toggleFlip() {
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  /// Empties the canvas and the text field.
  void _clearMessage() {
    _messageController.clear();
    setState(() {
      _messageText = '';
    });
  }

  /// Saves the message so it appears under the Saved chip.
  void _saveCurrentPhrase() {
    String phrase = _messageText.trim();
    if (phrase.isEmpty) {
      _showMessage('Write a message first');
      return;
    }
    bool wasAdded = PhraseStore.instance.addSavedPhrase(phrase);
    if (!wasAdded) {
      _showMessage('Already saved');
      return;
    }
    // The grid reads the store, so the new phrase appears under Saved.
    setState(() {});
    _showMessage('Phrase saved');
  }

  /// Opens the full screen version of the message.
  void _openFullScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return LargeTextScreen(message: _messageText.trim());
        },
      ),
    );
  }

  /// Opens the page that spells the message out in ASL letters.
  void _openFingerspell() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return FingerspellScreen(text: _messageText.trim(), pageKey: 'sos');
        },
      ),
    );
  }

  /// Opens the emergency sheet and refreshes the page afterwards, because
  /// the sheet can send the user to the Profile page to add a contact.
  Future<void> _openEmergencySheet() async {
    await showEmergencySheet(context);
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  /// Redraws the page after the Profile screen is closed, so a new badge
  /// text appears straight away.
  void _onProfileClosed() {
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  /// Asks the user to confirm before a saved phrase is deleted.
  void _confirmDeletePhrase(String phrase) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete this phrase?'),
          content: Text(phrase),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => _deletePhrase(dialogContext, phrase),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  /// Closes the dialog and removes the phrase from the saved list.
  void _deletePhrase(BuildContext dialogContext, String phrase) {
    Navigator.pop(dialogContext);
    PhraseStore.instance.removeSavedPhrase(phrase);
    // The grid reads the store, so an empty setState redraws it.
    setState(() {});
    _showMessage('Phrase deleted');
  }

  /// Shows one short message at the bottom of the screen.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Returns the phrases of the chip the user selected. Saved phrases come
  /// from the store, every other chip uses our built-in list.
  List<String> _phrasesToShow() {
    if (_selectedCategory == 'saved') {
      return PhraseStore.instance.savedPhrases;
    }
    return builtInPhrasesFor(_selectedCategory);
  }

  /// Returns the long press action, which only the Saved chip needs.
  VoidCallback? _longPressAction(String phrase) {
    if (_selectedCategory != 'saved') {
      return null;
    }
    return () => _confirmDeletePhrase(phrase);
  }

  /// Returns the Full screen action, or null while the message is empty so
  /// the button greys out instead of opening an empty page.
  VoidCallback? _fullScreenAction() {
    if (_messageText.trim().isEmpty) {
      return null;
    }
    return _openFullScreen;
  }

  /// Returns the Show in ASL action, or null while the message is empty.
  VoidCallback? _fingerspellAction() {
    if (_messageText.trim().isEmpty) {
      return null;
    }
    return _openFingerspell;
  }

  /// Builds the red ID badge card at the top of the page.
  Widget _buildIdBadge(String badgeText) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.danger,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Text(
        badgeText,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          height: 1.25,
        ),
      ),
    );
  }

  /// Builds the message, turned upside down when Flip is on, so the person
  /// standing in front of the user can read it.
  Widget _buildFlippableMessage(String message) {
    Widget messageText = Text(
      message,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: AppColors.textPrimary,
        fontSize: fontSizeForLength(message.length),
        fontWeight: FontWeight.bold,
        height: 1.1,
      ),
    );
    if (_isFlipped) {
      // quarterTurns 2 is half a circle, which is exactly upside down.
      return RotatedBox(quarterTurns: 2, child: messageText);
    }
    return messageText;
  }

  /// Builds what is inside the canvas: the hint, or the message itself.
  Widget _buildCanvasContent() {
    String message = _messageText.trim();
    if (message.isEmpty) {
      return const Text(
        'Tap a phrase or type a message',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textMuted, fontSize: 16),
      );
    }
    return _buildFlippableMessage(message);
  }

  /// Builds the big card that shows the current message.
  Widget _buildMessageCanvas() {
    return AppCard(
      child: ConstrainedBox(
        // The canvas keeps its height even when the message is short, so
        // the page does not jump while the user types.
        constraints: const BoxConstraints(minHeight: 160),
        child: Center(child: _buildCanvasContent()),
      ),
    );
  }

  /// Builds the text field under the canvas.
  Widget _buildMessageField() {
    return TextField(
      controller: _messageController,
      onChanged: _onMessageChanged,
      maxLines: 2,
      textInputAction: TextInputAction.done,
      decoration: const InputDecoration(hintText: 'Type or edit a message'),
    );
  }

  /// Builds the Speak and Full screen buttons.
  Widget _buildSpeakAndFullScreenRow() {
    return Row(
      children: [
        Expanded(
          child: OutlinedActionButton(
            label: 'Speak',
            icon: Icons.volume_up_outlined,
            onPressed: () => _showMessage('Speaking aloud is coming soon'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedActionButton(
            label: 'Full screen',
            icon: Icons.fullscreen,
            onPressed: _fullScreenAction(),
          ),
        ),
      ],
    );
  }

  /// Builds the Flip 180° and Show in ASL buttons.
  Widget _buildFlipAndAslRow() {
    return Row(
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
            label: 'Show in ASL',
            icon: Icons.sign_language,
            onPressed: _fingerspellAction(),
          ),
        ),
      ],
    );
  }

  /// Builds one phrase category chip.
  Widget _buildCategoryChip(String categoryId) {
    bool isSelected = categoryId == _selectedCategory;
    return ChoiceChip(
      label: Text(phraseCategoryLabel(categoryId)),
      selected: isSelected,
      showCheckmark: false,
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primaryDark,
      side: const BorderSide(color: AppColors.border),
      labelStyle: TextStyle(
        color: _chipTextColor(isSelected),
        fontWeight: FontWeight.w600,
      ),
      onSelected: (bool selected) => _onCategorySelected(categoryId),
    );
  }

  /// Picks the text color of a chip.
  Color _chipTextColor(bool isSelected) {
    if (isSelected) {
      return Colors.white;
    }
    return AppColors.textPrimary;
  }

  /// Builds the row of six phrase category chips.
  Widget _buildCategoryChips() {
    List<Widget> chips = [];
    for (String categoryId in phraseCategories) {
      chips.add(_buildCategoryChip(categoryId));
    }
    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }

  /// Builds the two column grid of quick phrase buttons.
  Widget _buildPhraseGrid(List<String> phrases) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: phrases.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.0,
      ),
      itemBuilder: (BuildContext gridContext, int index) {
        String phrase = phrases[index];
        return PhraseButton(
          text: phrase,
          color: phraseCategoryColor(_selectedCategory),
          onTap: () => _onPhraseTapped(phrase),
          onLongPress: _longPressAction(phrase),
        );
      },
    );
  }

  /// Builds the message shown when the Saved chip has no phrases yet.
  Widget _buildEmptyPhraseState() {
    return AppCard(
      child: Column(
        children: [
          const Icon(
            Icons.bookmark_border,
            size: 40,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 8),
          const Text(
            'No saved phrases yet. Write a message and tap Save phrase.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }

  /// Builds the Save phrase and Clear buttons.
  Widget _buildSaveAndClearRow() {
    return Row(
      children: [
        Expanded(
          child: OutlinedActionButton(
            label: 'Save phrase',
            icon: Icons.bookmark_add_outlined,
            onPressed: _saveCurrentPhrase,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedActionButton(
            label: 'Clear',
            icon: Icons.backspace_outlined,
            onPressed: _clearMessage,
          ),
        ),
      ],
    );
  }

  /// Builds the big red Emergency button at the bottom of the page.
  Widget _buildEmergencyButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _openEmergencySheet,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.danger,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(0, 64),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
        icon: const Icon(Icons.sos, size: 28),
        label: const Text('Emergency'),
      ),
    );
  }

  /// Builds the scrolling body under the page header.
  Widget _buildBody(String badgeText) {
    List<String> phrases = _phrasesToShow();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIdBadge(badgeText),
          const SizedBox(height: 12),
          _buildMessageCanvas(),
          const SizedBox(height: 12),
          _buildMessageField(),
          const SizedBox(height: 12),
          _buildSpeakAndFullScreenRow(),
          const SizedBox(height: 12),
          _buildFlipAndAslRow(),
          const SizedBox(height: 16),
          const SectionLabel(text: 'Quick phrases'),
          const SizedBox(height: 10),
          _buildCategoryChips(),
          const SizedBox(height: 12),
          if (phrases.isEmpty) _buildEmptyPhraseState(),
          if (phrases.isNotEmpty) _buildPhraseGrid(phrases),
          const SizedBox(height: 16),
          _buildSaveAndClearRow(),
          const SizedBox(height: 12),
          _buildEmergencyButton(),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The badge text is read on every build, so a change made on the
    // Profile page shows up as soon as the user comes back here.
    String badgeText = ProfileStore.instance.currentProfile.badgeText;
    return Column(
      children: [
        AslHeader(
          title: 'Emergency Communicator',
          pageKey: 'sos',
          onProfileClosed: _onProfileClosed,
        ),
        Expanded(child: _buildBody(badgeText)),
      ],
    );
  }
}
