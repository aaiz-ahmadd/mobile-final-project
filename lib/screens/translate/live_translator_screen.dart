// The Translate tab. The finished app will read letters from the camera;
// until the sign model is added, the demo letter strip takes its place and
// is labelled as a demo. Everything after the prediction is real: accepting
// letters, word suggestions, the message box and the reply card.

import 'package:flutter/material.dart';

import 'package:final_project/data/chat_store.dart';
import 'package:final_project/data/phrase_store.dart';
import 'package:final_project/data/sign_data.dart';
import 'package:final_project/data/word_list.dart';
import 'package:final_project/data/word_suggester.dart';
import 'package:final_project/models/chat_message.dart';
import 'package:final_project/models/contact.dart';
import 'package:final_project/models/sign.dart';
import 'package:final_project/screens/shared/fingerspell_screen.dart';
import 'package:final_project/screens/shared/large_text_screen.dart';
import 'package:final_project/screens/translate/translate_cards.dart';
import 'package:final_project/theme/app_colors.dart';
import 'package:final_project/widgets/app_card.dart';
import 'package:final_project/widgets/asl_header.dart';
import 'package:final_project/widgets/contact_picker_sheet.dart';
import 'package:final_project/widgets/outlined_action_button.dart';
import 'package:final_project/widgets/section_label.dart';

/// The key of the demo strip button that adds a space.
const String spaceKey = 'Space';

/// The key of the demo strip button that deletes the last character.
const String deleteKey = 'Del';

/// The Live Translator page.
class LiveTranslatorScreen extends StatefulWidget {
  const LiveTranslatorScreen({super.key});

  @override
  State<LiveTranslatorScreen> createState() => _LiveTranslatorScreenState();
}

/// Holds the status, the prediction, the message and its history.
class _LiveTranslatorScreenState extends State<LiveTranslatorScreen> {
  /// Holds the confirmed message.
  final TextEditingController _messageController = TextEditingController();

  /// Holds what the other person types as a reply.
  final TextEditingController _replyController = TextEditingController();

  /// The confirmed message, kept separately so the build method can use it.
  String _messageText = '';

  /// The reply the other person typed.
  String _replyText = '';

  /// True after Start is pressed. The real camera will follow this flag.
  bool _isListening = false;

  /// The chosen situation, which changes the words and phrases offered.
  String _situation = 'general';

  /// The letter the demo strip last set, or '' when there is none.
  String _predictedLetter = '';

  /// The messages from before the last changes, newest last, for Undo.
  final List<String> _messageHistory = [];

  @override
  void dispose() {
    _messageController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  /// Shows one short message at the bottom of the screen.
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  /// Puts a new message in the text field and on the page.
  void _setMessage(String text) {
    _messageController.text = text;
    setState(() {
      _messageText = text;
    });
  }

  /// Keeps the message as it is now, so Undo can bring it back.
  void _rememberForUndo() {
    _messageHistory.add(_messageText);
  }

  /// Keeps what the user typed in the message box.
  void _onMessageChanged(String text) {
    setState(() {
      _messageText = text;
    });
  }

  /// Keeps what the other person typed as a reply.
  void _onReplyChanged(String text) {
    setState(() {
      _replyText = text;
    });
  }

  /// Starts and pauses the recognition status.
  void _toggleListening() {
    setState(() {
      _isListening = !_isListening;
    });
  }

  /// Switches the situation dropdown.
  void _onSituationChanged(String? situation) {
    if (situation == null) {
      return;
    }
    setState(() {
      _situation = situation;
    });
  }

  /// Handles a tap on the demo strip. Letters become the live prediction,
  /// Space and Del change the message straight away.
  void _onDemoKeyTapped(String key) {
    if (!_isListening) {
      _showMessage('Press Start first');
      return;
    }
    if (key == spaceKey) {
      _addSpace();
      return;
    }
    if (key == deleteKey) {
      _deleteLastCharacter();
      return;
    }
    setState(() {
      _predictedLetter = key;
    });
  }

  /// Adds the predicted letter to the message. The prediction stays, so a
  /// double letter such as the LL of HELLO only needs a second tap.
  void _acceptLetter(String letter) {
    _rememberForUndo();
    _setMessage(_messageText + letter);
  }

  /// Adds a space to the message.
  void _addSpace() {
    _rememberForUndo();
    _setMessage('$_messageText ');
  }

  /// Removes the last character of the message.
  void _deleteLastCharacter() {
    if (_messageText.isEmpty) {
      return;
    }
    _rememberForUndo();
    _setMessage(_messageText.substring(0, _messageText.length - 1));
  }

  /// Puts the message back the way it was before the last change.
  void _undoLastChange() {
    if (_messageHistory.isEmpty) {
      _showMessage('Nothing to undo');
      return;
    }
    String previous = _messageHistory.removeLast();
    _setMessage(previous);
  }

  /// Empties the message.
  void _clearMessage() {
    _rememberForUndo();
    _setMessage('');
  }

  /// Replaces the word being spelled with a suggestion and adds a space.
  void _onSuggestionTapped(String word) {
    String partialWord = _partialWord();
    String keptPart = _messageText.substring(
      0,
      _messageText.length - partialWord.length,
    );
    _rememberForUndo();
    _setMessage('$keptPart$word ');
  }

  /// Puts a ready-made situation phrase in the message.
  void _onSituationPhraseTapped(String phrase) {
    _rememberForUndo();
    _setMessage(phrase);
  }

  /// Saves the message as a phrase, which the SOS page also reads.
  void _saveMessage() {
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
    _showMessage('Saved. Find it on the SOS page under Saved');
  }

  /// Opens the full screen version of the message.
  void _openLargeText() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return LargeTextScreen(message: _messageText.trim());
        },
      ),
    );
  }

  /// Sends the message to one chat of the Connect tab.
  Future<void> _shareToChat() async {
    String message = _messageText.trim();
    if (message.isEmpty) {
      _showMessage('Write a message first');
      return;
    }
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
        type: messageTypeText,
        text: message,
        isMine: true,
        time: DateTime.now(),
      ),
    );
    _showMessage('Sent to ${contact.name}');
  }

  /// Opens the page that spells the reply out in ASL letters.
  void _openReplyInAsl() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (BuildContext routeContext) {
          return FingerspellScreen(
            text: _replyText.trim(),
            pageKey: 'translate',
          );
        },
      ),
    );
  }

  /// Returns the word the user is still spelling: everything after the
  /// last space of the message.
  String _partialWord() {
    int lastSpace = _messageText.lastIndexOf(' ');
    if (lastSpace < 0) {
      return _messageText;
    }
    return _messageText.substring(lastSpace + 1);
  }

  /// Returns another letter from the same look-alike group as the
  /// prediction, or '' when that letter has no look-alikes.
  String _alternativeLetter() {
    if (_predictedLetter.isEmpty) {
      return '';
    }
    Sign? predictedSign = findSignById(_predictedLetter.toLowerCase());
    if (predictedSign == null) {
      return '';
    }
    Sign? otherSign = nextSignInCompareGroup(predictedSign);
    if (otherSign == null) {
      return '';
    }
    return otherSign.label;
  }

  /// Returns the keys of the demo strip: A to Z, then Space and Del.
  List<String> _demoKeys() {
    List<String> keys = [];
    for (Sign letterSign in alphabetSigns()) {
      keys.add(letterSign.label);
    }
    keys.add(spaceKey);
    keys.add(deleteKey);
    return keys;
  }

  /// Returns the Accept action, or null while there is no prediction.
  VoidCallback? _acceptAction() {
    if (_predictedLetter.isEmpty) {
      return null;
    }
    return () => _acceptLetter(_predictedLetter);
  }

  /// Returns the Show large action, or null while the message is empty.
  VoidCallback? _largeTextAction() {
    if (_messageText.trim().isEmpty) {
      return null;
    }
    return _openLargeText;
  }

  /// Builds the Alphabet and Words mode chips.
  Widget _buildModeChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Alphabet'),
          selected: true,
          showCheckmark: false,
          selectedColor: AppColors.primaryDark,
          side: const BorderSide(color: AppColors.border),
          labelStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          onSelected: (bool selected) => _showMessage('Alphabet mode is on'),
        ),
        // onSelected is null, which greys the chip out. Word level signing
        // needs a model we do not have yet.
        const ChoiceChip(
          label: Text('Words (soon)'),
          selected: false,
          showCheckmark: false,
          onSelected: null,
        ),
      ],
    );
  }

  /// Builds the menu entries of the situation dropdown.
  List<DropdownMenuItem<String>> _buildSituationItems() {
    List<DropdownMenuItem<String>> items = [];
    for (String situation in situationOptions) {
      items.add(
        DropdownMenuItem<String>(
          value: situation,
          child: Text(situationLabel(situation)),
        ),
      );
    }
    return items;
  }

  /// Builds the situation dropdown row.
  Widget _buildSituationRow() {
    return Row(
      children: [
        // The label shrinks and the menu keeps two thirds of the row, so a
        // large system text size cannot squeeze the menu away.
        const Flexible(
          child: Text(
            'Situation',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 2,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButton<String>(
              value: _situation,
              onChanged: _onSituationChanged,
              items: _buildSituationItems(),
              isExpanded: true,
              underline: const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds up to three word suggestion chips.
  Widget _buildSuggestionCard(List<String> suggestions) {
    List<Widget> chips = [];
    for (String word in suggestions) {
      chips.add(
        ActionChip(
          label: Text(word),
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.border),
          onPressed: () => _onSuggestionTapped(word),
        ),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Word suggestions'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ],
      ),
    );
  }

  /// Builds the Undo, Clear, Show large and Speak buttons.
  Widget _buildMessageButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedActionButton(
                label: 'Undo',
                icon: Icons.undo,
                onPressed: _undoLastChange,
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
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedActionButton(
                label: 'Show large',
                icon: Icons.fullscreen,
                onPressed: _largeTextAction(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedActionButton(
                label: 'Speak',
                icon: Icons.volume_up_outlined,
                onPressed: () => _showMessage('Speaking aloud is coming soon'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedActionButton(
                label: 'Share to chat',
                icon: Icons.send_outlined,
                onPressed: _shareToChat,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedActionButton(
                label: 'Save',
                icon: Icons.bookmark_add_outlined,
                onPressed: _saveMessage,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Builds the confirmed message card.
  Widget _buildMessageCard() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel(text: 'Confirmed message'),
          const SizedBox(height: 10),
          TextField(
            controller: _messageController,
            onChanged: _onMessageChanged,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Your message appears here',
            ),
          ),
          const SizedBox(height: 12),
          _buildMessageButtons(),
        ],
      ),
    );
  }

  /// Builds the quick phrase chips of the chosen situation.
  Widget _buildSituationPhraseCard() {
    List<Widget> chips = [];
    for (String phrase in situationPhrasesFor(_situation)) {
      chips.add(
        ActionChip(
          label: Text(phrase),
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.border),
          onPressed: () => _onSituationPhraseTapped(phrase),
        ),
      );
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(text: '${situationLabel(_situation)} phrases'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: chips),
        ],
      ),
    );
  }

  /// Builds the scrolling body under the page header.
  Widget _buildBody() {
    List<String> suggestions = suggestWords(_partialWord(), _situation);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildModeChips(),
          const SizedBox(height: 12),
          _buildSituationRow(),
          const SizedBox(height: 12),
          TranslateCameraCard(
            isListening: _isListening,
            onStartTapped: _toggleListening,
            onFlipTapped: () => _showMessage('Camera is coming soon'),
          ),
          const SizedBox(height: 12),
          DemoInputCard(keys: _demoKeys(), onKeyTapped: _onDemoKeyTapped),
          const SizedBox(height: 12),
          PredictionCard(
            predictedLetter: _predictedLetter,
            alternativeLetter: _alternativeLetter(),
            onAcceptTapped: _acceptAction(),
            onAlternativeTapped: () => _acceptLetter(_alternativeLetter()),
          ),
          const SizedBox(height: 12),
          if (suggestions.isNotEmpty) _buildSuggestionCard(suggestions),
          if (suggestions.isNotEmpty) const SizedBox(height: 12),
          _buildMessageCard(),
          const SizedBox(height: 12),
          _buildSituationPhraseCard(),
          const SizedBox(height: 12),
          ReplyCard(
            replyController: _replyController,
            replyText: _replyText,
            onReplyChanged: _onReplyChanged,
            onMicrophoneTapped: () =>
                _showMessage('Speech to text is coming soon'),
            onShowInAslTapped: _openReplyInAsl,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AslHeader(title: 'Live Translator', pageKey: 'translate'),
        Expanded(child: _buildBody()),
      ],
    );
  }
}
