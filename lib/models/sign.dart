// The plain data class for one sign in the dictionary.
// It only holds fields and a constructor, so every screen reads the same
// shape of data: the label, the category, how many hands it needs and
// the placeholder notes we will replace with our own text later.

/// One sign of the ASL dictionary.
class Sign {
  const Sign({
    required this.id,
    required this.label,
    required this.category,
    required this.hands,
    required this.frameCount,
    required this.notes,
    required this.steps,
    required this.compareGroup,
  });

  /// A short unique name, for example 'a' or 'thank_you'.
  final String id;

  /// The text shown to the user, for example 'A' or 'Thank you'.
  final String label;

  /// 'alphabet', 'greetings' or 'everyday'.
  final String category;

  /// 'one' for a one-handed sign, 'two' for a two-handed sign.
  final String hands;

  /// How many picture frames the sign has: 1 for letters, 3 for words.
  final int frameCount;

  /// Short placeholder text about the handshape.
  final String notes;

  /// Two or three short placeholder steps that explain the movement.
  final List<String> steps;

  /// The group of look-alike signs, for example 'asetmn', or '' if none.
  final String compareGroup;
}
