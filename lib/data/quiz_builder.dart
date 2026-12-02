// Builds the questions of a Learn quiz. This file is pure logic with no
// widgets, so it can be unit tested on its own. The Random object is passed
// in by the caller, which lets a test build the same quiz twice.

// Random comes from dart:math and shuffles the signs and the answers.
import 'dart:math';

import 'package:final_project/data/sign_data.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:final_project/models/sign.dart';

/// How many answers every question offers.
const int optionsPerQuestion = 4;

/// How many questions one quiz has.
const int questionsPerQuiz = 5;

/// The three categories of the quiz dropdown.
const List<String> quizCategories = ['alphabet', 'greetings', 'everyday'];

/// The two difficulties of the quiz dropdown.
const List<String> quizDifficulties = ['beginner', 'intermediate'];

/// Returns the menu text of a quiz category value.
String quizCategoryLabel(String category) {
  if (category == 'greetings') {
    return 'Greetings';
  }
  if (category == 'everyday') {
    return 'Everyday';
  }
  return 'Alphabet';
}

/// Returns the menu text of a quiz difficulty value.
String quizDifficultyLabel(String difficulty) {
  if (difficulty == 'intermediate') {
    return 'Intermediate';
  }
  return 'Beginner';
}

/// Returns the question shown above the answers. The alphabet asks for a
/// letter, the other two categories ask for a word.
String quizPromptFor(String category) {
  if (category == 'alphabet') {
    return 'Which letter does this sign represent?';
  }
  return 'Which word does this sign represent?';
}

/// Builds one quiz: count questions from the chosen category, each with
/// four different answers. Beginner takes the wrong answers from the same
/// category. Intermediate takes them from the look-alike group first, so
/// telling the signs apart is harder.
List<QuizQuestion> buildQuiz(
  String category,
  String difficulty,
  int count,
  Random random,
) {
  List<Sign> pool = signsOfQuizCategory(category);
  List<Sign> questionSigns = _pickQuestionSigns(pool, count, random);
  List<QuizQuestion> questions = [];
  for (Sign sign in questionSigns) {
    questions.add(_buildOneQuestion(sign, pool, difficulty, random));
  }
  return questions;
}

/// Returns every sign of one quiz category.
List<Sign> signsOfQuizCategory(String category) {
  List<Sign> signs = [];
  for (Sign sign in allSigns) {
    if (sign.category == category) {
      signs.add(sign);
    }
  }
  return signs;
}

/// Picks the signs the questions will ask about, in a random order and
/// without asking about the same sign twice.
List<Sign> _pickQuestionSigns(List<Sign> pool, int count, Random random) {
  List<Sign> shuffled = [];
  for (Sign sign in pool) {
    shuffled.add(sign);
  }
  shuffled.shuffle(random);
  List<Sign> picked = [];
  for (int index = 0; index < shuffled.length && index < count; index++) {
    picked.add(shuffled[index]);
  }
  return picked;
}

/// Builds one question: the correct answer plus three wrong ones.
QuizQuestion _buildOneQuestion(
  Sign sign,
  List<Sign> pool,
  String difficulty,
  Random random,
) {
  List<String> options = [sign.label];
  if (difficulty == 'intermediate') {
    // The look-alike signs come first, so an intermediate question asks
    // the user to tell M from N instead of M from Z.
    _addWrongOptions(options, _lookAlikeSigns(sign), sign, random);
  }
  _addWrongOptions(options, pool, sign, random);
  // A small category such as Greetings may not hold four signs, so the
  // rest of the dictionary fills the last answers.
  _addWrongOptions(options, allSigns, sign, random);
  options.shuffle(random);
  int correctIndex = options.indexOf(sign.label);
  return QuizQuestion(sign: sign, options: options, correctIndex: correctIndex);
}

/// Adds wrong answers from these candidates until the question has four
/// answers. The correct sign and any label already used are skipped.
void _addWrongOptions(
  List<String> options,
  List<Sign> candidates,
  Sign correctSign,
  Random random,
) {
  List<Sign> shuffled = [];
  for (Sign candidate in candidates) {
    if (candidate.id != correctSign.id) {
      shuffled.add(candidate);
    }
  }
  shuffled.shuffle(random);
  for (Sign candidate in shuffled) {
    if (options.length >= optionsPerQuestion) {
      return;
    }
    if (!options.contains(candidate.label)) {
      options.add(candidate.label);
    }
  }
}

/// Returns the signs of the same look-alike group, for example A, S, E, T
/// and N for the letter M.
List<Sign> _lookAlikeSigns(Sign sign) {
  List<Sign> group = [];
  if (sign.compareGroup.isEmpty) {
    return group;
  }
  for (Sign other in allSigns) {
    if (other.compareGroup == sign.compareGroup && other.id != sign.id) {
      group.add(other);
    }
  }
  return group;
}
