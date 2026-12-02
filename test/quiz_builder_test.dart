// Unit tests for the quiz builder. The Random object is given a fixed seed,
// so every run of the test builds exactly the same quiz.

// Random comes from dart:math and is seeded here to keep the tests stable.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:final_project/data/quiz_builder.dart';
import 'package:final_project/models/quiz_question.dart';
import 'package:final_project/models/sign.dart';

void main() {
  test('a quiz has five questions', () {
    List<QuizQuestion> questions = buildQuiz(
      'alphabet',
      'beginner',
      questionsPerQuiz,
      Random(1),
    );

    expect(questions.length, 5);
  });

  test('every question has four different answers', () {
    List<QuizQuestion> questions = buildQuiz(
      'alphabet',
      'beginner',
      questionsPerQuiz,
      Random(2),
    );

    for (QuizQuestion question in questions) {
      expect(question.options.length, optionsPerQuestion);
      List<String> seen = [];
      for (String option in question.options) {
        expect(seen.contains(option), isFalse);
        seen.add(option);
      }
    }
  });

  test('the correct answer is always one of the options', () {
    List<QuizQuestion> questions = buildQuiz(
      'alphabet',
      'beginner',
      questionsPerQuiz,
      Random(3),
    );

    for (QuizQuestion question in questions) {
      expect(question.options.contains(question.sign.label), isTrue);
      expect(question.correctLabel(), question.sign.label);
    }
  });

  test('a quiz never asks about the same sign twice', () {
    List<QuizQuestion> questions = buildQuiz(
      'greetings',
      'beginner',
      questionsPerQuiz,
      Random(4),
    );

    List<String> askedIds = [];
    for (QuizQuestion question in questions) {
      expect(askedIds.contains(question.sign.id), isFalse);
      askedIds.add(question.sign.id);
    }
  });

  test('beginner takes the wrong answers from the same category', () {
    List<QuizQuestion> questions = buildQuiz(
      'alphabet',
      'beginner',
      questionsPerQuiz,
      Random(5),
    );

    for (QuizQuestion question in questions) {
      for (String option in question.options) {
        expect(_isAlphabetLabel(option), isTrue);
      }
    }
  });

  test('intermediate prefers look-alike signs as wrong answers', () {
    List<QuizQuestion> questions = buildQuiz(
      'alphabet',
      'intermediate',
      questionsPerQuiz,
      Random(6),
    );

    for (QuizQuestion question in questions) {
      if (question.sign.compareGroup.isEmpty) {
        continue;
      }
      int lookAlikeCount = 0;
      for (String option in question.options) {
        if (option == question.sign.label) {
          continue;
        }
        if (_compareGroupOfLabel(option) == question.sign.compareGroup) {
          lookAlikeCount = lookAlikeCount + 1;
        }
      }
      // The group of A, S, E, T, M and N offers five look-alikes, so all
      // three wrong answers of such a question come from the group.
      int groupSize = _compareGroupSize(question.sign.compareGroup);
      int expectedCount = groupSize - 1;
      if (expectedCount > optionsPerQuestion - 1) {
        expectedCount = optionsPerQuestion - 1;
      }
      expect(lookAlikeCount, expectedCount);
    }
  });

  test('a small category still gets four answers', () {
    List<QuizQuestion> questions = buildQuiz(
      'greetings',
      'beginner',
      questionsPerQuiz,
      Random(7),
    );

    expect(questions.length, 5);
    for (QuizQuestion question in questions) {
      expect(question.options.length, optionsPerQuestion);
    }
  });

  test('the category helpers return our three lessons', () {
    expect(signsOfQuizCategory('alphabet').length, 26);
    expect(signsOfQuizCategory('greetings').length, 6);
    expect(signsOfQuizCategory('everyday').length, 14);
  });

  test('the prompt asks for a letter or a word', () {
    expect(quizPromptFor('alphabet'), 'Which letter does this sign represent?');
    expect(quizPromptFor('greetings'), 'Which word does this sign represent?');
  });
}

/// Tells whether this label belongs to one of the 26 letters.
bool _isAlphabetLabel(String label) {
  for (Sign sign in signsOfQuizCategory('alphabet')) {
    if (sign.label == label) {
      return true;
    }
  }
  return false;
}

/// Returns the look-alike group of the sign with this label.
String _compareGroupOfLabel(String label) {
  for (Sign sign in signsOfQuizCategory('alphabet')) {
    if (sign.label == label) {
      return sign.compareGroup;
    }
  }
  return '';
}

/// Counts how many letters are in one look-alike group.
int _compareGroupSize(String compareGroup) {
  int count = 0;
  for (Sign sign in signsOfQuizCategory('alphabet')) {
    if (sign.compareGroup == compareGroup) {
      count = count + 1;
    }
  }
  return count;
}
