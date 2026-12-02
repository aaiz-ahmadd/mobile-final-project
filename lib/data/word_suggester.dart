// Suggests how the word the user is spelling could end, so they do not
// have to fingerspell every letter. This file is pure logic with no
// widgets, so it can be unit tested on its own.

import 'package:final_project/data/word_list.dart';

/// How many suggestions the Translate page shows at once.
const int maxWordSuggestions = 3;

/// Returns up to three words that start with partialWord. The words of the
/// chosen situation come first, because somebody in a restaurant is more
/// likely to spell MENU than MEET. An empty partial word gives no
/// suggestions, because every word would match.
List<String> suggestWords(String partialWord, String situation) {
  String prefix = partialWord.trim().toUpperCase();
  List<String> suggestions = [];
  if (prefix.isEmpty) {
    return suggestions;
  }
  _addMatchingWords(suggestions, situationWordsFor(situation), prefix);
  _addMatchingWords(suggestions, commonWords, prefix);
  return suggestions;
}

/// Adds the candidates that start with the prefix, until there are three
/// suggestions. A word that is already suggested is skipped.
void _addMatchingWords(
  List<String> suggestions,
  List<String> candidates,
  String prefix,
) {
  for (String word in candidates) {
    if (suggestions.length >= maxWordSuggestions) {
      return;
    }
    if (word.startsWith(prefix) && !suggestions.contains(word)) {
      suggestions.add(word);
    }
  }
}
