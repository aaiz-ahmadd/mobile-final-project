// The built-in quick phrases of the SOS page, kept in memory for this build.
// It holds the six category chips, the color of each category and about six
// ready-made phrases per category, so the user can answer a stranger with
// one tap instead of typing a sentence in a stressful moment.

import 'package:flutter/material.dart';

import 'package:final_project/theme/app_colors.dart';

/// The ids of the six phrase chips, in the order they appear on the page.
const List<String> phraseCategories = [
  'general',
  'medical',
  'police',
  'food',
  'travel',
  'saved',
];

/// The phrases our team wrote for each built-in category. The 'saved'
/// category is not in here, because those phrases come from PhraseStore.
const Map<String, List<String>> builtInPhrases = {
  'general': [
    'Please write down what you are saying',
    'I use ASL',
    'Thank you',
    'Please speak slowly and face me',
    'Please give me a moment',
    'I do not understand',
  ],
  'medical': [
    'I need a doctor',
    'I am in pain',
    'Please call my emergency contact',
    'I am deaf. Please write to me',
    'I need my medicine',
    'Where does it hurt? Please point',
  ],
  'police': [
    'I am deaf. I cannot hear you',
    'I am going to reach for my documents',
    'Please write it down',
    'I need a sign language interpreter',
    'I do not understand',
    'Please call this number for me',
  ],
  'food': [
    'Can I see the menu?',
    'Water please',
    'No spice please',
    'Takeaway please',
    'How much is it?',
    'The bill please',
  ],
  'travel': [
    'Where is this bus going?',
    'How much is the fare?',
    'Which platform?',
    'Please tell me when we arrive',
    'I need a taxi',
    'Where is the exit?',
  ],
};

/// Returns the chip text of a phrase category.
String phraseCategoryLabel(String categoryId) {
  if (categoryId == 'medical') {
    return 'Medical';
  }
  if (categoryId == 'police') {
    return 'Police';
  }
  if (categoryId == 'food') {
    return 'Food';
  }
  if (categoryId == 'travel') {
    return 'Travel';
  }
  if (categoryId == 'saved') {
    return 'Saved';
  }
  return 'General';
}

/// Returns the color of the phrase buttons of a category, so the user can
/// recognise a medical or police phrase by its color alone.
Color phraseCategoryColor(String categoryId) {
  if (categoryId == 'medical') {
    return AppColors.danger;
  }
  if (categoryId == 'police') {
    return AppColors.phrasePolice;
  }
  if (categoryId == 'food') {
    return AppColors.phraseFood;
  }
  if (categoryId == 'travel') {
    return AppColors.phraseTravel;
  }
  if (categoryId == 'saved') {
    return AppColors.textMuted;
  }
  return AppColors.primary;
}

/// Returns the built-in phrases of a category, or an empty list for a
/// category that has none, such as 'saved'.
List<String> builtInPhrasesFor(String categoryId) {
  List<String>? phrases = builtInPhrases[categoryId];
  if (phrases != null) {
    return phrases;
  }
  return [];
}
