// The one shared list of phrases the user saved themselves.
// The SOS page writes to it with Save phrase and reads it under the Saved
// chip, and the Translate page saves confirmed messages into the same list.
// It lives in memory only, so it starts empty again after a restart.

/// Keeps the phrases the user saved for later.
class PhraseStore {
  // The one shared copy of the saved phrases for the whole app.
  static final PhraseStore instance = PhraseStore._internal();
  PhraseStore._internal();

  /// The saved phrases, newest last.
  final List<String> savedPhrases = [];

  /// Tells whether this exact phrase is already saved.
  bool isSaved(String text) {
    return savedPhrases.contains(text.trim());
  }

  /// Saves a phrase and returns true when it was added. Empty text and
  /// text that is already in the list are ignored.
  bool addSavedPhrase(String text) {
    String cleanText = text.trim();
    if (cleanText.isEmpty) {
      return false;
    }
    if (savedPhrases.contains(cleanText)) {
      return false;
    }
    savedPhrases.add(cleanText);
    return true;
  }

  /// Removes one saved phrase.
  void removeSavedPhrase(String text) {
    savedPhrases.remove(text);
  }

  /// Empties the list. There is one shared copy of this store, so the tests
  /// call this in setUp to make sure one test cannot affect the next one.
  void clearAll() {
    savedPhrases.clear();
  }
}
