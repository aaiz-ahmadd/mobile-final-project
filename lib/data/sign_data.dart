// The sign list of the dictionary, kept in memory for this build.
// It holds the 26 letters and 20 common words, the filter option values
// used by the Dictionary page, and the preset pairs of look-alike signs
// shown on the Compare page.

import 'package:final_project/models/sign.dart';

/// The placeholder handshape text, until our team writes the real notes.
const String placeholderNotes = 'Handshape notes coming soon.';

/// The placeholder movement steps, until our team writes the real ones.
const List<String> placeholderSteps = [
  'Step 1 – coming soon',
  'Step 2 – coming soon',
];

/// The values behind the four category chips, in the order they appear.
const List<String> categoryFilters = ['all', 'alphabet', 'words', 'favorites'];

/// The values behind the three options of the Hands dropdown.
const List<String> handsFilters = ['any', 'one', 'two'];

/// One preset pair of look-alike signs, shown as a chip on the Compare page.
class ComparePreset {
  const ComparePreset({required this.leftId, required this.rightId});

  /// The sign that goes in the left dropdown.
  final String leftId;

  /// The sign that goes in the right dropdown.
  final String rightId;
}

/// The look-alike pairs our users mix up most often.
const List<ComparePreset> comparePresets = [
  ComparePreset(leftId: 'm', rightId: 'n'),
  ComparePreset(leftId: 'a', rightId: 's'),
  ComparePreset(leftId: 'u', rightId: 'v'),
  ComparePreset(leftId: 'k', rightId: 'p'),
  ComparePreset(leftId: 'g', rightId: 'q'),
  ComparePreset(leftId: 'i', rightId: 'j'),
  ComparePreset(leftId: 'd', rightId: 'z'),
  ComparePreset(leftId: 'c', rightId: 'o'),
];

/// Every sign of the dictionary: the 26 letters first, then the 20 words.
final List<Sign> allSigns = _buildAllSigns();

/// Puts the letters and the words into one list.
List<Sign> _buildAllSigns() {
  List<Sign> signs = [];
  for (Sign letterSign in _buildAlphabetSigns()) {
    signs.add(letterSign);
  }
  for (Sign wordSign in _buildWordSigns()) {
    signs.add(wordSign);
  }
  return signs;
}

/// Builds A to Z, which all share the same category, hands and placeholders.
List<Sign> _buildAlphabetSigns() {
  List<Sign> signs = [];
  String letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  for (int index = 0; index < letters.length; index++) {
    String letter = letters[index];
    signs.add(
      Sign(
        id: letter.toLowerCase(),
        label: letter,
        category: 'alphabet',
        hands: 'one',
        frameCount: 1,
        notes: placeholderNotes,
        steps: placeholderSteps,
        compareGroup: _compareGroupForLetter(letter),
      ),
    );
  }
  return signs;
}

/// Returns the look-alike group of a letter, or '' when it has none.
String _compareGroupForLetter(String letter) {
  if ('ASETMN'.contains(letter)) {
    return 'asetmn';
  }
  if ('UVR'.contains(letter)) {
    return 'uvr';
  }
  if ('KP'.contains(letter)) {
    return 'kp';
  }
  if ('GQH'.contains(letter)) {
    return 'gqh';
  }
  if ('IJ'.contains(letter)) {
    return 'ij';
  }
  if ('DZ'.contains(letter)) {
    return 'dz';
  }
  if ('CO'.contains(letter)) {
    return 'co';
  }
  return '';
}

/// Builds the 6 greetings and the 14 everyday words.
List<Sign> _buildWordSigns() {
  return [
    _buildWordSign('hello', 'Hello', 'greetings', 'one'),
    _buildWordSign('good_morning', 'Good morning', 'greetings', 'two'),
    _buildWordSign('goodbye', 'Goodbye', 'greetings', 'one'),
    _buildWordSign('thank_you', 'Thank you', 'greetings', 'one'),
    _buildWordSign('please', 'Please', 'greetings', 'one'),
    _buildWordSign('sorry', 'Sorry', 'greetings', 'one'),
    _buildWordSign('yes', 'Yes', 'everyday', 'one'),
    _buildWordSign('no', 'No', 'everyday', 'one'),
    _buildWordSign('help', 'Help', 'everyday', 'two'),
    _buildWordSign('water', 'Water', 'everyday', 'one'),
    _buildWordSign('eat', 'Eat', 'everyday', 'one'),
    _buildWordSign('bathroom', 'Bathroom', 'everyday', 'one'),
    _buildWordSign('doctor', 'Doctor', 'everyday', 'two'),
    _buildWordSign('name', 'Name', 'everyday', 'two'),
    _buildWordSign('friend', 'Friend', 'everyday', 'two'),
    _buildWordSign('family', 'Family', 'everyday', 'two'),
    _buildWordSign('where', 'Where', 'everyday', 'one'),
    _buildWordSign('what', 'What', 'everyday', 'two'),
    _buildWordSign('deaf', 'Deaf', 'everyday', 'one'),
    _buildWordSign('understand', 'Understand', 'everyday', 'one'),
  ];
}

/// Builds one word sign, because all 20 words share the same frame count,
/// the same placeholder text and no compare group.
Sign _buildWordSign(String id, String label, String category, String hands) {
  return Sign(
    id: id,
    label: label,
    category: category,
    hands: hands,
    frameCount: 3,
    notes: placeholderNotes,
    steps: placeholderSteps,
    compareGroup: '',
  );
}

/// Returns the 26 letter signs in A to Z order. The Learn camera practice
/// and the fingerspelling slideshow both step through this list.
List<Sign> alphabetSigns() {
  List<Sign> letters = [];
  for (Sign sign in allSigns) {
    if (sign.category == 'alphabet') {
      letters.add(sign);
    }
  }
  return letters;
}

/// Returns the sign with this id, or null when the id is unknown.
Sign? findSignById(String signId) {
  for (Sign sign in allSigns) {
    if (sign.id == signId) {
      return sign;
    }
  }
  return null;
}

/// Returns the next sign of the same look-alike group, or null if there
/// is none. The Compare button on the detail page uses it to fill the
/// right hand side of the comparison.
Sign? nextSignInCompareGroup(Sign sign) {
  if (sign.compareGroup.isEmpty) {
    return null;
  }
  List<Sign> group = [];
  for (Sign other in allSigns) {
    if (other.compareGroup == sign.compareGroup) {
      group.add(other);
    }
  }
  if (group.length < 2) {
    return null;
  }
  int position = 0;
  for (int index = 0; index < group.length; index++) {
    if (group[index].id == sign.id) {
      position = index;
    }
  }
  int nextPosition = position + 1;
  if (nextPosition >= group.length) {
    nextPosition = 0;
  }
  return group[nextPosition];
}

/// Returns the chip text of a category filter value.
String categoryFilterLabel(String value) {
  if (value == 'alphabet') {
    return 'Alphabet';
  }
  if (value == 'words') {
    return 'Words';
  }
  if (value == 'favorites') {
    return 'Favorites';
  }
  return 'All';
}

/// Returns the menu text of a hands filter value.
String handsFilterLabel(String value) {
  if (value == 'one') {
    return 'One-handed';
  }
  if (value == 'two') {
    return 'Two-handed';
  }
  return 'Any';
}

/// Returns the tag text that describes how many hands a sign needs.
String handsTagLabel(String hands) {
  if (hands == 'two') {
    return 'Two-handed';
  }
  return 'One-handed';
}

/// Returns the tag text of the category of a sign.
String categoryTagLabel(String category) {
  if (category == 'alphabet') {
    return 'Alphabet';
  }
  if (category == 'greetings') {
    return 'Greetings';
  }
  return 'Everyday';
}
