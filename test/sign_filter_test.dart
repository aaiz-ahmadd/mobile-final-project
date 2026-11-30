// Unit tests for the dictionary filter.
// They run without any screen, because filterSigns() is plain Dart, and
// they cover the search box, the four chips, the hands menu and the
// case where nothing matches.

import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/sign_data.dart';
import 'package:final_project/data/sign_filter.dart';
import 'package:final_project/models/sign.dart';

/// Collects the labels of a result list, so a test can read easily.
List<String> labelsOf(List<Sign> signs) {
  List<String> labels = [];
  for (Sign sign in signs) {
    labels.add(sign.label);
  }
  return labels;
}

void main() {
  test('search finds every label that contains the text', () {
    List<Sign> results = filterSigns(allSigns, 'hel', 'all', 'any', []);
    List<String> labels = labelsOf(results);

    expect(labels, contains('Hello'));
    expect(labels, contains('Help'));
    expect(labels, isNot(contains('Water')));
  });

  test('search ignores capital letters and spaces around the text', () {
    List<Sign> results = filterSigns(allSigns, '  THANK ', 'all', 'any', []);

    expect(results.length, 1);
    expect(results[0].label, 'Thank you');
  });

  test('the Alphabet chip keeps only the 26 letters', () {
    List<Sign> results = filterSigns(allSigns, '', 'alphabet', 'any', []);

    expect(results.length, 26);
    expect(results[0].label, 'A');
    expect(results[25].label, 'Z');
  });

  test('the Words chip keeps only the greetings and everyday signs', () {
    List<Sign> results = filterSigns(allSigns, '', 'words', 'any', []);
    List<String> labels = labelsOf(results);

    expect(results.length, 20);
    expect(labels, contains('Good morning'));
    expect(labels, isNot(contains('A')));
  });

  test('the Favorites chip keeps only the saved signs', () {
    List<String> favoriteIds = ['a', 'water'];
    List<Sign> results = filterSigns(
      allSigns,
      '',
      'favorites',
      'any',
      favoriteIds,
    );
    List<String> labels = labelsOf(results);

    expect(results.length, 2);
    expect(labels, contains('A'));
    expect(labels, contains('Water'));
  });

  test('the hands filter works together with the category chip', () {
    List<Sign> twoHandedWords = filterSigns(allSigns, '', 'words', 'two', []);
    List<Sign> twoHandedLetters = filterSigns(
      allSigns,
      '',
      'alphabet',
      'two',
      [],
    );
    List<String> labels = labelsOf(twoHandedWords);

    expect(labels, contains('Help'));
    expect(labels, isNot(contains('Water')));
    // Every letter of the alphabet is signed with one hand.
    expect(twoHandedLetters.length, 0);
  });

  test('a search with no match returns an empty list', () {
    List<Sign> results = filterSigns(allSigns, 'zzz', 'all', 'any', []);

    expect(results.isEmpty, true);
  });
}
