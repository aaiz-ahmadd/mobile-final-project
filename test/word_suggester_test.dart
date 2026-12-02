// Unit tests for the word suggester of the Translate page: prefix matching,
// the situation words coming first, the limit of three and the empty case.

import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/word_suggester.dart';

void main() {
  test('suggests only words that start with the partial word', () {
    List<String> suggestions = suggestWords('HEL', 'general');

    expect(suggestions.isNotEmpty, isTrue);
    for (String word in suggestions) {
      expect(word.startsWith('HEL'), isTrue);
    }
    expect(suggestions.contains('HELLO'), isTrue);
    expect(suggestions.contains('HELP'), isTrue);
  });

  test('ignores capital letters and spaces around the partial word', () {
    expect(suggestWords(' hel ', 'general'), suggestWords('HEL', 'general'));
  });

  test('offers the words of the situation first', () {
    List<String> general = suggestWords('ME', 'general');
    List<String> restaurant = suggestWords('ME', 'restaurant');

    expect(general[0], 'ME');
    expect(restaurant[0], 'MENU');
  });

  test('never returns more than three suggestions', () {
    expect(suggestWords('T', 'restaurant').length, maxWordSuggestions);
    expect(suggestWords('S', 'campus').length, maxWordSuggestions);
  });

  test('an empty partial word gives no suggestions', () {
    expect(suggestWords('', 'general'), <String>[]);
    expect(suggestWords('   ', 'restaurant'), <String>[]);
  });

  test('a partial word that matches nothing gives no suggestions', () {
    expect(suggestWords('ZZZ', 'general'), <String>[]);
  });

  test('the same word is never suggested twice', () {
    List<String> suggestions = suggestWords('W', 'restaurant');

    List<String> seen = [];
    for (String word in suggestions) {
      expect(seen.contains(word), isFalse);
      seen.add(word);
    }
  });
}
